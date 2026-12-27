#!/usr/bin/env python3
"""Generate reviewable Oracle INSERT text for adzp188 FR child tables.

The generated SQL only fills dzgi_t (source tables), dzgc_t (field order), and
dzgd_t (custom field definitions).  The dzga_t header and the tm.wc parameter
stay owned by the adzp188 screen; the INSERT ... SELECT statements copy the
header's environment-owned values (dzga005 / dzga006) instead of hard-coding
them.

Usage:
    python adzp188_sql.py <spec.json>
    python adzp188_sql.py <spec.json> --replace --out fill-spec.sql

--replace emits DELETE statements for the exact element/version/mode.  Review
the result and take a backup before using it.  This helper never connects to a
database and never executes SQL.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any


CODE_RE = re.compile(r"^[a-z][a-z0-9_]{0,19}$")
TABLE_RE = re.compile(r"^[a-z][a-z0-9_]{0,14}$")
FIELD_RE = re.compile(r"^[a-z][a-z0-9_]{0,39}$")
TYPE_RE = re.compile(r"^[a-z][a-z0-9_]{0,29}$")


def fail(message: str) -> None:
    raise ValueError(message)


def need_text(obj: dict[str, Any], key: str, what: str) -> str:
    value = obj.get(key)
    if not isinstance(value, str) or not value.strip():
        fail(f"{what} 缺少非空字符串 {key}")
    return value


def sql_str(value: str) -> str:
    return "'" + value.replace("'", "''") + "'"


def compact(value: str) -> str:
    return " ".join(value.split())


def normalize_spec(raw: Any) -> dict[str, Any]:
    if not isinstance(raw, dict):
        fail("spec 顶层必须是 JSON object")

    top_unknown = set(raw) - {
        "code",
        "version",
        "custom_flag",
        "tables",
        "custom_fields",
        "fields",
        "notes",
    }
    if top_unknown:
        fail(f"spec 有未知字段: {', '.join(sorted(top_unknown))}")

    code = need_text(raw, "code", "spec")
    if not CODE_RE.fullmatch(code):
        fail("code 必须是小写字母开头的小写字母/数字/下划线，最长 20（adzp188 临时表长度）")

    version = raw.get("version")
    if isinstance(version, bool) or not isinstance(version, int) or not 1 <= version < 10**10:
        fail("version 必须是正整数且不超过 number(10)（取当前草稿的 dzga002）")

    custom_flag = need_text(raw, "custom_flag", "spec")
    if not re.fullmatch(r"[a-z]", custom_flag):
        fail("custom_flag 取该元件 dzga_t.dzga006 的单字符值，例如 c 或 s")

    tables = raw.get("tables")
    if not isinstance(tables, list) or not tables:
        fail("tables 必须是非空数组，第一张放主表")
    for i, table in enumerate(tables, 1):
        if not isinstance(table, str) or not TABLE_RE.fullmatch(table):
            fail(f"tables[{i}] 不是合法的 T100 表编号: {table!r}")
    if len(set(tables)) != len(tables):
        fail("tables 不要重复；一张表只列一次")

    custom_fields = raw.get("custom_fields", [])
    if custom_fields is None:
        custom_fields = []
    if not isinstance(custom_fields, list):
        fail("custom_fields 必须是数组")

    normalized_custom: dict[str, dict[str, str]] = {}
    for i, item in enumerate(custom_fields, 1):
        if not isinstance(item, dict):
            fail(f"custom_fields[{i}] 必须是 object")
        unknown = set(item) - {"name", "description", "type", "formula"}
        if unknown:
            fail(f"custom_fields[{i}] 有未知字段: {', '.join(sorted(unknown))}")
        name = need_text(item, "name", f"custom_fields[{i}]")
        if len(name) > 30 or not name.startswith("l_") or not FIELD_RE.fullmatch(name):
            fail(
                f"自订字段 {name!r} 必须是 l_ 开头、小写字母/数字/下划线、最长 30"
            )
        if name in normalized_custom:
            fail(f"自订字段重复: {name}")
        description = compact(need_text(item, "description", f"自订字段 {name}"))
        if len(description) > 80:
            fail(f"自订字段 {name} 的说明超过 80 字符")
        field_type = need_text(item, "type", f"自订字段 {name}")
        if "." in field_type:
            ref_table, ref_column = field_type.split(".", 1)
        else:
            ref_table, ref_column = "type_t", field_type
        if not TABLE_RE.fullmatch(ref_table) or not TYPE_RE.fullmatch(ref_column):
            fail(
                f"自订字段 {name} 的 type 应写 参照表.字段，"
                f"例如 type_t.chr100 / type_t.num20_6 / type_t.dat"
                f"（实际字段需在环境核对）"
            )
        if len(ref_table) + 1 + len(ref_column) > 20:
            fail(f"自订字段 {name} 的型态参照完整长度超过 dzgd004 的 20 字符")
        formula = item.get("formula", "NULL")
        if not isinstance(formula, str):
            fail(f"自订字段 {name} 的 formula 必须是字符串")
        formula = formula.strip() or "NULL"
        if len(formula) > 2000:
            fail(f"自订字段 {name} 的 formula 超过 dzgd006 的 2000 字符")
        if "\x00" in formula:
            fail(f"自订字段 {name} 的 formula 含非法字符")
        normalized_custom[name] = {
            "name": name,
            "description": description,
            "type": ref_table + "." + ref_column,
            "ref_table": ref_table,
            "formula": formula,
        }

    fields = raw.get("fields")
    if not isinstance(fields, list) or not fields:
        fail("fields 必须是非空数组，按临时表业务列的先后顺序排列")
    normalized_fields: list[dict[str, str]] = []
    seen_names: set[str] = set()
    for i, item in enumerate(fields, 1):
        if not isinstance(item, dict):
            fail(f"fields[{i}] 必须是 object")
        unknown = set(item) - {"name", "table"}
        if unknown:
            fail(f"fields[{i}] 有未知字段: {', '.join(sorted(unknown))}")
        name = need_text(item, "name", f"fields[{i}]")
        if not FIELD_RE.fullmatch(name):
            fail(f"fields[{i}].name 不是合法的字段变量名: {name!r}")
        if name in seen_names:
            fail(f"fields 里同名字段重复: {name}")
        seen_names.add(name)
        if name in normalized_custom:
            if "table" in item:
                fail(f"自订字段 {name} 不要在 fields 里再写 table；类型在 custom_fields 定义")
            normalized_fields.append(
                {
                    "name": name,
                    "table": normalized_custom[name]["ref_table"],
                    "custom": "Y",
                }
            )
        else:
            table = need_text(item, "table", f"fields[{i}]")
            if table not in tables:
                fail(f"字段 {name} 的来源表 {table} 不在 tables 中")
            normalized_fields.append({"name": name, "table": table, "custom": "N"})

    for name in normalized_custom:
        if name not in seen_names:
            fail(f"自订字段 {name} 已定义但未按所需位置放入 fields")

    return {
        "code": code,
        "version": version,
        "custom_flag": custom_flag,
        "tables": tables,
        "custom_fields": [normalized_custom[f["name"]] for f in normalized_fields if f["custom"] == "Y"],
        "fields": normalized_fields,
        "notes": str(raw.get("notes", "")),
    }


def header_filter(spec: dict[str, Any]) -> str:
    return (
        f"h.dzga001 = {sql_str(spec['code'])}"
        f" AND h.dzga002 = {spec['version']}"
        f" AND h.dzga006 = {sql_str(spec['custom_flag'])}"
    )


def where_key(prefix: str, spec: dict[str, Any]) -> str:
    return (
        f"{prefix}001 = {sql_str(spec['code'])}"
        f" AND {prefix}002 = {spec['version']}"
        f" AND {prefix}{'006' if prefix == 'dzgi' else '009' if prefix == 'dzgc' else '008'}"
        f" = {sql_str(spec['custom_flag'])}"
    )


def header_select(extra: str, spec: dict[str, Any]) -> str:
    return (
        "SELECT h.dzga001, h.dzga002"
        + extra
        + "\n  FROM dzga_t h\n WHERE "
        + header_filter(spec)
        + ";"
    )


def build_sql(spec: dict[str, Any], replace: bool) -> str:
    code = spec["code"]
    ver = spec["version"]
    flag = spec["custom_flag"]
    out: list[str] = []
    add = out.append

    add("-- =====================================================================")
    add(f"-- adzp188 FR 规格子表：{code} / version {ver} / custom_flag {flag}")
    add("-- Generated by tt-dev-fr/scripts/adzp188_sql.py")
    add("-- =====================================================================")
    add("-- 用途：补 dzgi_t（资料表）、dzgc_t（字段）、dzgd_t（自订字段）。")
    add("-- 不动 dzga_t（主档）与 dzgj_t（参数 tm.wc）；它们应由 adzp188 保存底稿产生。")
    add("-- 运行前：关闭该元件的 adzp188 窗口；备份目标规格；确认是当前草稿版次与标志。")
    add("-- 运行后：核对笔数/顺序 → COMMIT（异常则 ROLLBACK）→ 重开 adzp188 载入 →")
    add("--         点“保存底稿”“生成报表元件(4gl)”，不要默认生成报表样板。")
    if spec["notes"]:
        add("-- 备注：" + compact(spec["notes"]).replace("\n", " "))
    add("")
    add("-- [0] 变更前只读核对：头档应 1 笔且为 FR；dzgi/dzgc/dzgd 预期为 0。")
    add(
        "SELECT dzga001, dzga002, dzga003, dzga004, dzga005, dzga006, dzgastus"
    )
    add("  FROM dzga_t")
    add(
        f" WHERE dzga001 = {sql_str(code)} AND dzga002 = {ver}"
        f" AND dzga006 = {sql_str(flag)};"
    )
    add(
        "SELECT 'dzgi_t' AS tab, COUNT(*) AS cnt FROM dzgi_t WHERE "
        + where_key("dzgi", spec)
    )
    add("UNION ALL SELECT 'dzgc_t', COUNT(*) FROM dzgc_t WHERE " + where_key("dzgc", spec))
    add("UNION ALL SELECT 'dzgd_t', COUNT(*) FROM dzgd_t WHERE " + where_key("dzgd", spec))
    add("UNION ALL SELECT 'dzgj_t', COUNT(*) FROM dzgj_t WHERE " + where_key("dzgj", spec) + ";")
    add("")

    if replace:
        add("-- [1] 仅删除这个 code/version/custom_flag 的旧三张子表（需已备份）。")
        add("-- 注意：这不是 UI 的整组重建；本脚本不清 dzgb/dzge/dzgf/dzgh/dzgj。")
        add("-- 若链接/筛选/排版/参数等子表已有内容，先停手；--replace 只适用于空的旧草稿。")
        add("DELETE FROM dzgi_t WHERE " + where_key("dzgi", spec) + ";")
        add("DELETE FROM dzgc_t WHERE " + where_key("dzgc", spec) + ";")
        add("DELETE FROM dzgd_t WHERE " + where_key("dzgd", spec) + ";")
        add("")
    else:
        add("-- 本脚本未包含 DELETE。若 [0] 的 dzgi/dzgc/dzgd 不是 0，请勿执行 INSERT；")
        add("-- 先备份并在确认允许覆盖旧草稿后，用 --replace 重新生成。")
        add("")

    add("-- [2] 资料表 dzgi_t：按顺序，主表放第一。")
    for seq, table in enumerate(spec["tables"], 1):
        add(
            "INSERT INTO dzgi_t (dzgi001,dzgi002,dzgi003,dzgi004,dzgi005,dzgi006)"
        )
        add(
            header_select(
                f", {seq}, {sql_str(table)}, h.dzga005, h.dzga006", spec
            )
        )
    add("")

    add("-- [3] 自订字段 dzgd_t：名称、型态参照、说明、生成器公式占位。")
    custom_fields = [f for f in spec["fields"] if f["custom"] == "Y"]
    for item in custom_fields:
        add(
            "INSERT INTO dzgd_t (dzgd001,dzgd002,dzgd003,dzgd004,dzgd005,dzgd006,dzgd007,dzgd008)"
        )
        extra = (
            f", {sql_str(item['name'])}, "
            f"{sql_str(spec_custom(spec, item['name'])['type'])}, "
            f"{sql_str(spec_custom(spec, item['name'])['description'])}, "
            f"{sql_str(spec_custom(spec, item['name'])['formula'])}, "
            "h.dzga005, h.dzga006"
        )
        add(header_select(extra, spec))
    add("")

    add("-- [4] 字段 dzgc_t：顺序就是临时表业务列顺序；dzgc005=1 为 Both。")
    for seq, item in enumerate(spec["fields"], 1):
        add(
            "INSERT INTO dzgc_t (dzgc001,dzgc002,dzgc003,dzgc004,dzgc005,dzgc006,dzgc007,dzgc008,dzgc009)"
        )
        extra = (
            f", {seq}, {sql_str(item['name'])}, '1', {sql_str(item['custom'])}, "
            f"{sql_str(item['table'])}, h.dzga005, h.dzga006"
        )
        add(header_select(extra, spec))
    add("")

    add("-- [5] 变更后只读核对：dzgi={0}、dzgc={1}、dzgd={2}；dzgj 至少有 tm.wc。".format(
        len(spec["tables"]), len(spec["fields"]), len(custom_fields)
    ))
    add(
        "SELECT 'dzgi_t' AS tab, COUNT(*) AS cnt FROM dzgi_t WHERE "
        + where_key("dzgi", spec)
    )
    add("UNION ALL SELECT 'dzgc_t', COUNT(*) FROM dzgc_t WHERE " + where_key("dzgc", spec))
    add("UNION ALL SELECT 'dzgd_t', COUNT(*) FROM dzgd_t WHERE " + where_key("dzgd", spec))
    add("UNION ALL SELECT 'dzgj_t', COUNT(*) FROM dzgj_t WHERE " + where_key("dzgj", spec) + ";")
    add("")
    add("SELECT dzgi003, dzgi004 FROM dzgi_t WHERE " + where_key("dzgi", spec) + " ORDER BY dzgi003;")
    add(
        "SELECT dzgc003, dzgc004, dzgc005, dzgc006, dzgc007 "
        "FROM dzgc_t WHERE "
        + where_key("dzgc", spec)
        + " ORDER BY dzgc003;"
    )
    add(
        "SELECT dzgj003, dzgj004, dzgj005, dzgj006 "
        "FROM dzgj_t WHERE "
        + where_key("dzgj", spec)
        + " ORDER BY dzgj003;"
    )
    add("")
    add("-- 核对无误后，由执行者手动 COMMIT；有异常则 ROLLBACK。")
    add("-- COMMIT;")
    return "\n".join(out) + "\n"


def spec_custom(spec: dict[str, Any], name: str) -> dict[str, str]:
    for item in spec["custom_fields"]:
        if item["name"] == name:
            return item
    raise KeyError(name)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Generate reviewable Oracle SQL for adzp188 FR child tables."
    )
    parser.add_argument("spec", type=Path, help="JSON spec file (UTF-8)")
    parser.add_argument(
        "--replace",
        action="store_true",
        help="also emit DELETE for the exact code/version/custom_flag before INSERTs",
    )
    parser.add_argument("--out", type=Path, help="write SQL to this file instead of stdout")
    args = parser.parse_args()

    try:
        raw = json.loads(args.spec.read_text(encoding="utf-8-sig"))
        spec = normalize_spec(raw)
        sql = build_sql(spec, args.replace)
    except (OSError, json.JSONDecodeError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    if args.out:
        args.out.write_text(sql, encoding="utf-8", newline="\n")
        print(
            f"Wrote {args.out}: tables={len(spec['tables'])}, "
            f"fields={len(spec['fields'])}, "
            f"custom={sum(1 for f in spec['fields'] if f['custom'] == 'Y')}",
            file=sys.stderr,
        )
    else:
        sys.stdout.write(sql)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
