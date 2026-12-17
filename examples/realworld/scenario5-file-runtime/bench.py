#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""R228: scenario5 性能基准（固定化基线，替代手工探针）。

生成固定规模的夹具（xlsx/csv 各 5000 行），对 CLI 装载各跑 3 次取中位，
输出基线对比。用法:
    python bench.py [--cli <src.exe 路径>]
"""
import csv
import os
import statistics
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.abspath(__file__))
_out = None
_up = ROOT
for _ in range(4):
    cand = os.path.join(_up, "out")
    if os.path.isdir(cand):
        _out = cand
        break
    _up = os.path.dirname(_up)
OUT = _out if _out else os.path.join(ROOT, "out")
CLI = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1].endswith(".exe") \
    else os.path.join(ROOT, "_build", "native", "debug", "build", "src", "src.exe")
PLAN = os.path.join(OUT, "r215_plan.json")


def gen_fixtures():
    try:
        import openpyxl
    except ImportError:
        print("openpyxl missing, skip xlsx fixture")
        return None
    p = os.path.join(OUT, "bench_big.xlsx")
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "big"
    ws.append(["id", "v"])
    for i in range(1, 5001):
        ws.append([i, "v%d" % i])
    wb.save(p)
    c = os.path.join(OUT, "bench_big.csv")
    with open(c, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["id", "v"])
        for i in range(1, 5001):
            w.writerow([i, "v%d" % i])
    return p, c


def run(cli, plan, data):
    t0 = time.time()
    subprocess.run([cli, plan, data, "-o", os.devnull],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=120)
    return (time.time() - t0) * 1000


def main():
    fixtures = gen_fixtures()
    if fixtures is None:
        return 1
    xlsx, csvf = fixtures
    results = {}
    for label, data in (("xlsx", xlsx), ("csv", csvf)):
        times = [run(CLI, PLAN, data) for _ in range(3)]
        results[label] = statistics.median(times)
        print("bench %-4s median=%.1fms  samples=%s" % (label, results[label],
                                                        ["%.0f" % t for t in times]))
    if results.get("csv", 1e9) > 500:
        print("WARN: csv baseline exceeded 500ms")
        return 1
    if results.get("xlsx", 1e9) > 10000:
        print("WARN: xlsx baseline exceeded 10s")
        return 1
    print("bench OK (thresholds: csv<=500ms, xlsx<=10s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
