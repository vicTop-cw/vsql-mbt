"""vsql_task_executor.templates: 任务模板库(R20).

为 fist-mbt 依赖做准备: fist-mbt 的任务派发需预置常见任务类型模板——
本模块提供三类预置模板(moonbit 代码/vsql 注解 SQL/混合), 每类含:
- 默认 target/js|native 与依赖声明
- 源码骨架(可直接编译执行的最小可用形态)
- 沙箱预检(模板自身须过 sandbox 静态检查)

模板类型(与 codec task_type 对齐):
- moonbit: 纯 MoonBit 代码任务(默认, js/native 双 target)
- vsql: 注解 SQL 任务(走主项目编译链 emit-sql)
- mixed: 混合任务(MoonBit 代码调用 vsql 编译产物)

用法:
  from vsql_task_executor.templates import get_template, list_templates
  tpl = get_template("moonbit-hello")       # 按名取模板
  tpl = list_templates()                    # 列出全部模板名
  blob = codec.compress_from_string(tpl.src, target=tpl.target, ...)
"""
import io
import os

from .sandbox import check_source, SandboxViolation

# 模板定义: name → {task_type, target, lang, dependencies, src, desc}
_TEMPLATES = {
    "moonbit-hello": {
        "task_type": "moonbit",
        "target": "js",
        "lang": "moonbit",
        "dependencies": "",
        "desc": "最小可用 MoonBit 代码任务(hello world, 编译执行冒烟)",
        "src": 'fn main {\n  println("hello from vsql-task-executor")\n}\n',
    },
    "moonbit-sum": {
        "task_type": "moonbit",
        "target": "js",
        "lang": "moonbit",
        "dependencies": "",
        "desc": "计算类任务骨架(循环累加, 平方和示例)",
        "src": 'fn main {\n  let mut sum : Int = 0\n  for i in 1..<11 {\n    sum = sum + i * i\n  }\n  println("sum_of_squares=" + sum.to_string())\n}\n',
    },
    "moonbit-native": {
        "task_type": "moonbit",
        "target": "native",
        "lang": "moonbit",
        "dependencies": "",
        "desc": "native 目标任务骨架(原生可执行产出)",
        "src": 'fn main {\n  println("native task executed")\n}\n',
    },
    "vsql-emit": {
        "task_type": "vsql",
        "target": "js",
        "lang": "vsql",
        "dependencies": "",
        "dialect": "postgres",
        "desc": "注解 SQL 任务骨架(走主项目编译链 emit-sql, PG 方言)",
        "src": '--@var schema dwd\nCREATE TABLE IF NOT EXISTS ${schema}.tasks (\n  task_id SERIAL PRIMARY KEY,\n  name VARCHAR(128) NOT NULL\n);\n',
    },
    "vsql-spark": {
        "task_type": "vsql",
        "target": "js",
        "lang": "vsql",
        "dependencies": "",
        "dialect": "spark",
        "desc": "注解 SQL 任务骨架(Spark 方言, 跑批工作流)",
        "src": '--@var { run_date <- run_date --}\nINSERT OVERWRITE TABLE dwd.orders_daily PARTITION (dt=\'${run_date}\')\nSELECT order_id, customer_id FROM ods.orders_stg WHERE dt = \'${run_date}\';\n',
    },
    "mixed-vsql-call": {
        "task_type": "moonbit",
        "target": "js",
        "lang": "moonbit",
        "dependencies": "",
        "desc": "混合任务骨架(MoonBit 代码调用 vsql 编译产物, 占位)",
        "src": 'fn main {\n  // 混合任务: 此处调用 vsql 编译产物(占位, 实际集成待阶段二)\n  println("mixed task: vsql artifact call placeholder")\n}\n',
    },
}


class Template:
    """任务模板(不可变值对象)。"""

    __slots__ = ("name", "task_type", "target", "lang", "dependencies", "dialect", "src", "desc")

    def __init__(self, name, spec):
        self.name = name
        self.task_type = spec.get("task_type", "moonbit")
        self.target = spec.get("target", "js")
        self.lang = spec.get("lang", "moonbit")
        self.dependencies = spec.get("dependencies", "")
        self.dialect = spec.get("dialect", "")
        self.src = spec["src"]
        self.desc = spec.get("desc", "")

    def __repr__(self):
        return (f"Template(name={self.name!r}, task_type={self.task_type!r}, "
                f"target={self.target!r}, lang={self.lang!r})")


def get_template(name):
    """按名取模板; 不存在抛 KeyError(含可用模板名提示)。"""
    if name not in _TEMPLATES:
        raise KeyError(f"unknown template: {name} (available: {', '.join(sorted(_TEMPLATES))})")
    tpl = Template(name, _TEMPLATES[name])
    # R20: 模板自身须过沙箱静态检查(模板质量门禁)
    if tpl.lang == "moonbit":
        check_source(tpl.src)  # violation 抛 SandboxViolation(模板质量问题应暴露)
    return tpl


def list_templates():
    """列出全部模板名(排序)。"""
    return sorted(_TEMPLATES.keys())


def templates_by_type(task_type):
    """按 task_type 过滤模板(moonbit|vsql)。"""
    return [n for n, s in _TEMPLATES.items() if s.get("task_type") == task_type]


def validate_all():
    """全模板沙箱验证(R20 质量门禁): 返回 (ok_count, violations)。"""
    ok = 0
    violations = []
    for name in _TEMPLATES:
        try:
            get_template(name)
            ok += 1
        except SandboxViolation as e:
            violations.append((name, str(e)))
    return ok, violations
