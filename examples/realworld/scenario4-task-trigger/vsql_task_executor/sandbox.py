"""vsql_task_executor.sandbox: 安全沙箱基础层(R18).

为 fist-mbt 依赖做准备: fist-mbt 的 BUG-4(run_check 无 allowlist)与本执行器
同构缺口——任务代码直接编译执行无隔离。本模块提供三层基础防护:

1. 源码静态检查(危险模式拒绝): 编译前扫描源码, 拒绝已知危险模式
   - 网络外联: import 网络库(moonbitlang 无原生网络, 但防 FFI 绕过)
   - 文件系统越权: 绝对路径写操作(只允许 workdir 内)
   - 进程派生: 防 system/exec 类调用
   - 反射/动态代码: 防 eval 类绕过
2. 临时目录隔离: 每任务独立 mkdtemp(已有 R10 基础, 强化为强制)
3. 进程组隔离: _run_isolated 已有(R10), 强化超时 kill 语义

容器/gVisor 级隔离是生产硬化方向(阶段三), 本层是基础防护(阶段一)。

检查规则(静态, 编译前):
- DENY_PATTERNS: 危险模式正则集(命中即拒绝, error_code='sandbox_deny')
- WARN_PATTERNS: 警告模式(不阻断, 记录到 result)
"""
import re
import io
import os

# 危险模式(命中即拒绝): 网络/文件系统越权/进程派生/动态代码
DENY_PATTERNS = [
    # 网络外联(moonbit 无原生网络库, 防 FFI 绕过与未来扩展)
    (r"\bimport\s*\{[^}]*\b(net|http|socket|tls)\b", "network import"),
    (r"\b(sys|os)\.(system|exec|popen|spawn)\b", "process spawn"),
    # R90: Python 标准库越权(subprocess/网络客户端——moonbit 沙箱同样拒绝)
    (r"\bsubprocess\b", "subprocess module"),
    (r"\b(urllib|urllib2|requests|http\.client|ftplib|telnetlib|smtplib)\b", "network client"),
    # 文件系统越权(绝对路径写, 只允许 workdir 相对)
    (r"\b(write|open|create|remove|rename|mkdir)\s*\(\s*[\"'][A-Za-z]:[\\/]", "absolute path write (Windows)"),
    (r"\b(write|open|create|remove|rename|mkdir)\s*\(\s*[\"']/(?!tmp|var/tmp)", "absolute path write (Unix)"),
    # 动态代码/反射(防 eval 类绕过)
    (r"\b(eval|exec|compile|Function)\s*\(", "dynamic code execution"),
    (r"\b__import__\b|\bimportlib\b", "dynamic import"),
    # FFI 绕过(moonbit 的 C FFI 可绕过静态检查, 保守拒绝)
    (r"#(borrow|no_esi)\b.*\b(unsafe|foreign)\b", "FFI unsafe"),
    (r"\bunsafe\s*\{", "unsafe block"),
]

# 警告模式(不阻断, 记录): 可疑但合法的模式
WARN_PATTERNS = [
    (r"\bprocess\b|\bchild_process\b", "process reference (review)"),
    (r"\benvironment\b|\benv_var\b", "environment access (review)"),
    (r"\bsecret\b|\bpassword\b|\btoken\b|\bcredential\b", "credential literal (review)"),
]

# 编译产物白名单(moon build 只应产出 _build/ 内文件)
ARTIFACT_WHITELIST_PREFIXES = ("_build/", "src/", "moon.mod", "moon.pkg")


class SandboxViolation(Exception):
    """沙箱违规(危险模式命中)。"""

    def __init__(self, reason, pattern_index):
        self.reason = reason
        self.pattern_index = pattern_index
        super().__init__(f"sandbox deny: {reason} (pattern #{pattern_index})")


def scan_source(src):
    """源码静态扫描: 返回 (violations, warnings) 列表。

    violations: [(reason, pattern_index)] —— 命中即拒绝(error_code='sandbox_deny')
    warnings: [(reason, pattern_index)] —— 记录不阻断
    """
    violations = []
    warnings = []
    for idx, (pattern, reason) in enumerate(DENY_PATTERNS):
        if re.search(pattern, src, re.IGNORECASE | re.MULTILINE):
            violations.append((reason, idx))
    for idx, (pattern, reason) in enumerate(WARN_PATTERNS):
        if re.search(pattern, src, re.IGNORECASE | re.MULTILINE):
            warnings.append((reason, idx))
    return violations, warnings


def check_source(src):
    """检查源码安全性: 有 violation 抛 SandboxViolation, 否则返回 warnings。"""
    violations, warnings = scan_source(src)
    if violations:
        reason, idx = violations[0]
        raise SandboxViolation(reason, idx)
    return warnings


def check_artifact_paths(proj_dir):
    """编译产物路径白名单检查: _build/ 外的意外写入报警(不阻断)。"""
    unexpected = []
    build_dir = os.path.join(proj_dir, "_build")
    for root, dirs, files in os.walk(proj_dir):
        # 跳过 _build 内(合法产物区)
        if root.startswith(build_dir):
            continue
        for fn in files:
            full = os.path.join(root, fn)
            rel = os.path.relpath(full, proj_dir).replace(os.sep, "/")
            if not any(rel.startswith(p) for p in ARTIFACT_WHITELIST_PREFIXES):
                unexpected.append(rel)
    return unexpected


def make_sandbox_guard(src):
    """工厂: 返回 guard 函数(编译前调用, violation 抛异常)。"""
    def guard():
        return check_source(src)
    return guard
