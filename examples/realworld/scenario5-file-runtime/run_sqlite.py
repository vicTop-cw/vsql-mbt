#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""R210: 执行 vsql-file-runtime 生成的合并 SQL（数据装载 + plan 查询），
查询结果落 CSV。Python 3.6+ 兼容（p3 Anaconda 环境实测基线）。

用法:
    python run_sqlite.py <merged.sql> [result.csv]

合并 SQL 由 vsql-file-runtime 生成：文件数据装载（CREATE TABLE + INSERT）
+ plan.json 业务查询语句。最后一条 SELECT 的结果集写入 result.csv。
注意：Python 3.6 的 executescript 不保留 SELECT 结果集——数据装载先整体
执行，再单独执行脚本中的最后一条 SELECT 取回结果。
"""
import csv
import sqlite3
import sys


def main():
    if len(sys.argv) < 2:
        print("usage: run_sqlite.py <merged.sql> [result.csv]")
        return 2
    sql_path = sys.argv[1]
    out_path = sys.argv[2] if len(sys.argv) > 2 else ""

    with open(sql_path, encoding="utf-8") as f:
        sql = f.read()

    conn = sqlite3.connect(":memory:")
    # R215: Excel 序列数 → ISO 日期（epoch 1899-12-30）。
    # 查询示例: SELECT excel_date(dt) FROM types;
    import datetime

    def excel_date(days):
        return (
            datetime.date(1899, 12, 30) + datetime.timedelta(days=float(days))
        ).isoformat()

    conn.create_function("excel_date", 1, excel_date)
    try:
        # 1) 数据装载 + 全部语句整体执行（executescript 无结果集）
        conn.executescript(sql)
        # 2) 单独执行脚本中的最后一条 SELECT 取回结果（正则提取，容忍 ;;）
        import re
        sel = re.findall(r"SELECT[^;]*", sql, re.I)
        last = sel[-1].strip() if sel else ""
        cur = conn.execute(last) if last else None
        headers = [d[0] for d in cur.description] if cur and cur.description else []
        rows = cur.fetchall() if cur else []
    finally:
        conn.close()

    if out_path:
        with open(out_path, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(headers)
            for r in rows:
                w.writerow([("" if v is None else v) for v in r])
        print("result written: %s (%d rows)" % (out_path, len(rows)))
    else:
        print("columns: %s" % headers)
        for r in rows:
            print(r)
    return 0


if __name__ == "__main__":
    sys.exit(main())
