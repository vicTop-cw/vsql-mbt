"""vsql_task_executor.lineage: 任务血缘(R55).

为 fist-mbt 依赖做准备: depends_on 列(R26)存储逗号分隔 task_id 串——
本模块解析 depends_on 链, 输出 mermaid/dot 双格式可视化 + 拓扑排序 + 环检测。

血缘语义:
  - 节点: 任务(task_id + task_name + status)
  - 边: depends_on(A 依赖 B → B→A 边, B 先执行 A 后执行)
  - 拓扑排序: 执行序(依赖先于被依赖者)
  - 环检测: depends_on 成环时拒绝可视化(死锁风险, 报错)

输出格式:
  - mermaid: graph LR 流程(A-->B 依赖边)——看板/文档嵌入
  - dot:     digraph(与 vsql-mbt 主项目 emit/dot.mbt 结构对拍)
"""
import os
import io

# 环检测最大深度(防 depends_on 成环死循环)
MAX_LINEAGE_DEPTH = 100


class LineageError(Exception):
    """血缘错误(环检测/深度超限)。"""


def parse_depends_on(depends_on_str):
    """解析 depends_on 串(逗号分隔 task_id)→ [int] 列表。

    空串/None → []; 非法项(非数字)跳过(容错)。
    """
    if not depends_on_str:
        return []
    ids = []
    for part in str(depends_on_str).split(","):
        p = part.strip()
        if p.isdigit():
            ids.append(int(p))
    return ids


def build_lineage(tasks):
    """构建血缘图: tasks=[{task_id, task_name, status, depends_on}, ...] → 图结构。

    返回 {nodes: {tid: {name, status}}, edges: [(from, to)], roots: [tid], leaves: [tid]}。
    edges 方向: (依赖, 被依赖)——依赖先执行。
    """
    nodes = {}
    edges = []
    dep_map = {}  # tid → [依赖 tid]
    for t in tasks:
        tid = t["task_id"]
        nodes[tid] = {"name": t.get("task_name", "?"), "status": t.get("status", "?")}
        deps = parse_depends_on(t.get("depends_on", ""))
        dep_map[tid] = deps
        for d in deps:
            edges.append((d, tid))  # 依赖 d → 被依赖 tid(d 先执行)
    # roots: 无依赖的任务(入口); leaves: 无被依赖的任务(出口)
    depended = set(to for _from, to in edges)
    roots = [tid for tid in nodes if tid not in depended]
    leaves = [tid for tid in nodes if tid not in set(f for f, _t in edges)]
    return {"nodes": nodes, "edges": edges, "roots": roots, "leaves": leaves, "dep_map": dep_map}


def detect_cycle(lineage):
    """环检测: depends_on 成环抛 LineageError(死锁风险)。

    DFS 三色标记(白=未访/灰=在栈/黑=完成)——灰节点再访即环。
    """
    dep_map = lineage["dep_map"]
    color = {tid: 0 for tid in lineage["nodes"]}  # 0=白 1=灰 2=黑

    def dfs(tid, path):
        if tid not in color:
            return  # 依赖的任务不在本图(外部依赖)——跳过
        if color[tid] == 1:
            cycle = path[path.index(tid):] + [tid]
            raise LineageError("depends_on cycle detected: " + " -> ".join(str(c) for c in cycle))
        if color[tid] == 2:
            return
        color[tid] = 1
        for d in dep_map.get(tid, []):
            dfs(d, path + [tid])
        color[tid] = 2

    for tid in lineage["nodes"]:
        if color[tid] == 0:
            dfs(tid, [])


def topological_order(lineage):
    """拓扑排序: 执行序(依赖先于被依赖者)。Kahn 算法。

    返回 [tid] 列表(拓扑序); 有环时抛 LineageError(环检测先行)。
    """
    detect_cycle(lineage)  # 环检测先行(拓扑排序遇环会死循环)
    dep_map = lineage["dep_map"]
    nodes = lineage["nodes"]
    # 入度: 被依赖数(仅计图内依赖——外部依赖(任务不在本图)不阻塞拓扑, R71)
    in_degree = {tid: sum(1 for d in dep_map.get(tid, []) if d in nodes)
                 for tid in nodes}
    # 反向边: 依赖 → 被依赖列表(依赖完成后减少被依赖入度)
    reverse = {tid: [] for tid in nodes}
    for tid in nodes:
        for d in dep_map.get(tid, []):
            if d in reverse:
                reverse[d].append(tid)
    # Kahn: 入度 0 入队(R66: heapq 维持稳定序, 替代每轮 sort 的 O(n²) 退化)
    import heapq
    queue = [tid for tid in nodes if in_degree[tid] == 0]
    heapq.heapify(queue)
    order = []
    while queue:
        tid = heapq.heappop(queue)  # 稳定序(task_id 升序, 可复现) O(log n)
        order.append(tid)
        for dependent in reverse.get(tid, []):
            in_degree[dependent] -= 1
            if in_degree[dependent] == 0:
                heapq.heappush(queue, dependent)
    if len(order) != len(nodes):
        raise LineageError("topological order incomplete: %d/%d (cycle or external dep)" % (len(order), len(nodes)))
    return order


def to_mermaid(lineage, order=None):
    """mermaid 输出: graph LR 流程(依赖边 A-->B, 拓扑序节点)。

    order: 拓扑序(None=自动计算); 节点标签含 task_name + status。
    """
    if order is None:
        order = topological_order(lineage)
    nodes = lineage["nodes"]
    lines = ["graph LR"]
    # 节点定义(按拓扑序, 稳定可复现)
    for tid in order:
        n = nodes[tid]
        # mermaid 节点 ID 安全化(非字母数字 → 下划线)
        nid = "t" + str(tid)
        label = n["name"].replace("\\", "\\\\").replace('"', "'").replace("[", "(").replace("]", ")")
        lines.append(f'    {nid}["{label}\\n[{n["status"]}]"]')
    # 边(依赖 → 被依赖)
    for frm, to in lineage["edges"]:
        if frm in nodes and to in nodes:
            lines.append(f"    t{frm} --> t{to}")
    return "\n".join(lines)


def to_dot(lineage, order=None):
    """dot 输出: digraph(与 vsql-mbt 主项目 emit/dot.mbt 结构对拍, rankdir=LR)。"""
    if order is None:
        order = topological_order(lineage)
    nodes = lineage["nodes"]
    lines = ["digraph lineage {", "    rankdir=LR;"]
    for tid in order:
        n = nodes[tid]
        nid = "t" + str(tid)
        label = n["name"].replace("\\", "\\\\").replace('"', "'")
        lines.append(f'    {nid} [label="{label}\\n[{n["status"]}]"];')
    for frm, to in lineage["edges"]:
        if frm in nodes and to in nodes:
            lines.append(f"    t{frm} -> t{to};")
    lines.append("}")
    return "\n".join(lines)


def render_lineage(tasks, fmt="mermaid"):
    """一键渲染: tasks → mermaid/dot 文本(含拓扑排序+环检测)。

    fmt: "mermaid"(缺省) | "dot"; 环检测失败抛 LineageError。
    """
    lineage = build_lineage(tasks)
    detect_cycle(lineage)
    order = topological_order(lineage)
    if fmt == "dot":
        return to_dot(lineage, order)
    return to_mermaid(lineage, order)
