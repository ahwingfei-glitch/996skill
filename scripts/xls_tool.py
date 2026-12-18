#!/usr/bin/env python3
"""
996 Engine cfg_*.xls Inspection, Search, Validation & Safe-Backup Edit Tool.

Requirements:
    pip install xlrd xlwt xlutils

Usage examples:
    python xls_tool.py inspect cfg_equip.xls
    python xls_tool.py search cfg_monster.xls --col Name --contains 教主
    python xls_tool.py validate cfg_equip.xls
    python xls_tool.py validate cfg_mongen.xls
    python xls_tool.py update cfg_monster.xls --match-col Name --match-val 白野猪 --set-col HP --set-val 50000
"""

import argparse
import datetime
import os
import shutil
import sys
import xlrd


def is_comment_row(sheet, row_idx):
    v = str(sheet.cell_value(row_idx, 0)).strip()
    return v.startswith("//") or v == ""


def detect_schema(sheet):
    """Detect English header row and first data row in a 996 cfg_*.xls sheet."""
    header_row = None
    first_data_row = None

    for r in range(min(sheet.nrows, 10)):
        c0 = str(sheet.cell_value(r, 0)).strip()
        if not c0.startswith("//"):
            first_data_row = r
            break

    if first_data_row is None:
        first_data_row = min(sheet.nrows, 4)

    # Search backwards from first_data_row - 1 for the field-name row
    for r in range(first_data_row - 1, -1, -1):
        vals = [str(sheet.cell_value(r, c)).strip().lstrip("/;") for c in range(sheet.ncols)]
        non_empty = [v for v in vals if v]
        ascii_like = sum(1 for v in non_empty if v.replace("_", "").isascii() and len(v) <= 32)
        if non_empty and ascii_like >= max(2, len(non_empty) // 2):
            header_row = r
            break

    if header_row is None and first_data_row > 0:
        header_row = first_data_row - 1

    headers = []
    if header_row is not None:
        for c in range(sheet.ncols):
            h = str(sheet.cell_value(header_row, c)).strip().lstrip("/; ")
            headers.append(h if h else f"Col{c}")
    else:
        headers = [f"Col{c}" for c in range(sheet.ncols)]

    return header_row, first_data_row, headers


def format_cell(val):
    if isinstance(val, float) and val.is_integer():
        return str(int(val))
    return str(val).strip()


def cmd_inspect(args):
    wb = xlrd.open_workbook(args.file)
    sh = wb.sheet_by_index(0)
    hrow, drow, headers = detect_schema(sh)
    data_count = sum(1 for r in range(drow, sh.nrows) if not is_comment_row(sh, r))
    print(f"File: {os.path.basename(args.file)}")
    print(f"Sheet[0]: {sh.name} | Total rows: {sh.nrows} | Data rows: {data_count} | Cols: {sh.ncols}")
    print(f"Detected header_row={hrow}, first_data_row={drow}")
    print("\nColumns:")
    for i, h in enumerate(headers):
        print(f"  [{i:02d}] {h}")
    if drow < sh.nrows:
        print(f"\nSample data rows (up to {args.samples}):")
        shown = 0
        for r in range(drow, sh.nrows):
            if is_comment_row(sh, r):
                continue
            row_dict = {headers[c]: format_cell(sh.cell_value(r, c)) for c in range(min(sh.ncols, 10))}
            print(f"  Row {r}: {row_dict}")
            shown += 1
            if shown >= args.samples:
                break


def resolve_col(headers, col_spec):
    if col_spec.isdigit():
        idx = int(col_spec)
        if 0 <= idx < len(headers):
            return idx
    for i, h in enumerate(headers):
        if h.lower() == col_spec.lower():
            return i
    raise ValueError(f"Column '{col_spec}' not found. Available: {headers[:20]}...")


def cmd_search(args):
    wb = xlrd.open_workbook(args.file)
    sh = wb.sheet_by_index(0)
    _, drow, headers = detect_schema(sh)
    col_idx = resolve_col(headers, args.col)
    hits = 0
    for r in range(drow, sh.nrows):
        if is_comment_row(sh, r):
            continue
        val = format_cell(sh.cell_value(r, col_idx))
        if args.contains.lower() in val.lower():
            preview = {headers[c]: format_cell(sh.cell_value(r, c)) for c in range(min(sh.ncols, 12))}
            print(f"[Row {r}] {preview}")
            hits += 1
            if hits >= args.limit:
                break
    print(f"Total shown: {hits}")


def cmd_validate(args):
    wb = xlrd.open_workbook(args.file)
    sh = wb.sheet_by_index(0)
    _, drow, headers = detect_schema(sh)
    fname = os.path.basename(args.file).lower()
    issues = []

    # Check duplicate primary keys in Col 0 for keyed tables
    keyed_tables = ("cfg_equip", "cfg_item", "cfg_monster", "cfg_npclist", "cfg_newtask", "cfg_buff", "cfg_store")
    if any(fname.startswith(k) for k in keyed_tables):
        seen = {}
        for r in range(drow, sh.nrows):
            if is_comment_row(sh, r):
                continue
            k = format_cell(sh.cell_value(r, 0))
            if k in seen:
                issues.append(f"[DUP_KEY] Row {r} duplicates ID '{k}' (first seen Row {seen[k]})")
            else:
                seen[k] = r

    # Table-specific 996 red-line checks
    if fname.startswith("cfg_equip"):
        try:
            sn_col = resolve_col(headers, "ShowName")
            for r in range(drow, sh.nrows):
                if not is_comment_row(sh, r) and format_cell(sh.cell_value(r, sn_col)) == "0":
                    issues.append(f"[SHOWNAME_ZERO] Row {r}: ShowName is '0' (must be blank if unused)")
        except ValueError:
            pass

    if fname.startswith("cfg_mongen"):
        for r in range(drow, sh.nrows):
            if is_comment_row(sh, r) or sh.ncols < 11:
                continue
            by_death = format_cell(sh.cell_value(r, 10))
            count = format_cell(sh.cell_value(r, 5))
            if by_death == "1" and count != "1":
                mon = format_cell(sh.cell_value(r, 3))
                issues.append(f"[MONGEN_DEATH_COUNT] Row {r} ({mon}): RespawnByDeath=1 requires Count=1 (got {count})")

    if fname.startswith("cfg_monitems"):
        try:
            cf_col = resolve_col(headers, "CHUFA")
            for r in range(drow, sh.nrows):
                if not is_comment_row(sh, r) and format_cell(sh.cell_value(r, cf_col)):
                    issues.append(f"[CHUFA_NO_DROP] Row {r}: CHUFA is set -> engine will ONLY trigger script and NOT drop item")
        except ValueError:
            pass

    if issues:
        print(f"Found {len(issues)} issue(s) in {fname}:")
        for item in issues[:50]:
            print(" ", item)
        if len(issues) > 50:
            print(f"  ... and {len(issues) - 50} more.")
    else:
        print(f"OK: No red-line issues found in {fname}.")


def cmd_update(args):
    from xlutils.copy import copy as xl_copy

    wb_r = xlrd.open_workbook(args.file, formatting_info=True)
    sh_r = wb_r.sheet_by_index(0)
    _, drow, headers = detect_schema(sh_r)
    m_col = resolve_col(headers, args.match_col)
    s_col = resolve_col(headers, args.set_col)

    matched_rows = []
    for r in range(drow, sh_r.nrows):
        if is_comment_row(sh_r, r):
            continue
        if format_cell(sh_r.cell_value(r, m_col)) == args.match_val:
            matched_rows.append(r)

    if not matched_rows:
        print(f"No rows matched {args.match_col} == '{args.match_val}'. Nothing changed.")
        return

    ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    bak_path = f"{args.file}.bak_{ts}"
    shutil.copy2(args.file, bak_path)
    print(f"Backup created: {bak_path}")

    wb_w = xl_copy(wb_r)
    sh_w = wb_w.get_sheet(0)
    new_val = args.set_val
    if new_val.lstrip("-").isdigit():
        new_val = int(new_val)

    for r in matched_rows:
        old_val = format_cell(sh_r.cell_value(r, s_col))
        sh_w.write(r, s_col, new_val)
        print(f"  Row {r}: {headers[s_col]} '{old_val}' -> '{new_val}'")

    wb_w.save(args.file)
    print(f"Saved {len(matched_rows)} updated row(s) to {args.file}")


def main():
    p = argparse.ArgumentParser(description="996 Engine cfg_*.xls helper tool")
    sub = p.add_subparsers(dest="cmd", required=True)

    p_ins = sub.add_parser("inspect", help="Inspect sheet schema, columns, and sample rows")
    p_ins.add_argument("file")
    p_ins.add_argument("--samples", type=int, default=3)
    p_ins.set_defaults(func=cmd_inspect)

    p_src = sub.add_parser("search", help="Search rows by column substring")
    p_src.add_argument("file")
    p_src.add_argument("--col", required=True, help="Column name or 0-based index")
    p_src.add_argument("--contains", required=True)
    p_src.add_argument("--limit", type=int, default=20)
    p_src.set_defaults(func=cmd_search)

    p_val = sub.add_parser("validate", help="Run 996 red-line sanity checks on a table")
    p_val.add_argument("file")
    p_val.set_defaults(func=cmd_validate)

    p_upd = sub.add_parser("update", help="Backup and update matching cell values")
    p_upd.add_argument("file")
    p_upd.add_argument("--match-col", required=True)
    p_upd.add_argument("--match-val", required=True)
    p_upd.add_argument("--set-col", required=True)
    p_upd.add_argument("--set-val", required=True)
    p_upd.set_defaults(func=cmd_update)

    args = p.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
