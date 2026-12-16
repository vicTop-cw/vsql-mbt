#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""R200: 版本一致性校验——moon.mod / CLI_VERSION / CHANGELOG 三处必须一致。

用法: python scripts/check_version.py [期望版本]
退出码: 0=一致; 1=不一致
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def fail(msg):
    print("version mismatch: %s" % msg)
    sys.exit(1)


def main():
    moon_mod = (ROOT / "moon.mod").read_text(encoding="utf-8")
    m = re.search(r'version\s*=\s*"([^"]+)"', moon_mod)
    mod_version = m.group(1) if m else None
    cli_mbt = (ROOT / "adapters" / "cli" / "cli.mbt").read_text(encoding="utf-8")
    m = re.search(r'CLI_VERSION\s*=\s*"([^"]+)"', cli_mbt)
    cli_version = m.group(1) if m else None
    changelog = (ROOT / "CHANGELOG.md").read_text(encoding="utf-8")
    m = re.search(r"^## \[([0-9]+\.[0-9]+\.[0-9]+)\]", changelog, re.M)
    log_version = m.group(1) if m else None

    if not mod_version:
        fail("moon.mod has no version")
    if not cli_version:
        fail("adapters/cli/cli.mbt has no CLI_VERSION")
    if not log_version:
        fail("CHANGELOG.md has no release entry")

    if mod_version != cli_version:
        fail("moon.mod(%s) != CLI_VERSION(%s)" % (mod_version, cli_version))
    if mod_version != log_version:
        fail("moon.mod(%s) != CHANGELOG(%s)" % (mod_version, log_version))

    expected = sys.argv[1] if len(sys.argv) > 1 else None
    if expected and mod_version != expected:
        fail("expected %s, got %s" % (expected, mod_version))
    print("version consistency OK: %s (moon.mod / CLI_VERSION / CHANGELOG)" % mod_version)


if __name__ == "__main__":
    main()
