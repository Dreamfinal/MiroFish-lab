"""
post_exporter.py — read a simulation's actions.jsonl (both platforms) and
reformat every record into an xlsx workbook or a self-contained HTML feed.

Read-only over uploads/; no LLM, no DB. One jsonl line = one row/card.
Streams line-by-line (never loads a whole actions file into RAM).
"""

import io
import os
import json
from html import escape

from ..config import Config

COLUMNS = ["round_num", "timestamp", "platform", "agent_name", "action_type", "content", "success"]


def _platform_files(simulation_id):
    """Existing actions.jsonl paths for both platforms, with legacy single-file fallback."""
    base = os.path.join(Config.OASIS_SIMULATION_DATA_DIR, simulation_id)
    files = [
        (os.path.join(base, "twitter", "actions.jsonl"), "twitter"),
        (os.path.join(base, "reddit", "actions.jsonl"), "reddit"),
    ]
    existing = [(p, plat) for p, plat in files if os.path.exists(p)]
    if not existing:
        legacy = os.path.join(base, "actions.jsonl")
        if os.path.exists(legacy):
            existing = [(legacy, "")]
    return existing


def _row_from_data(data, default_platform):
    """Map one parsed jsonl record to an export row dict."""
    args = data.get("action_args") or {}
    content = args.get("content", "") if isinstance(args, dict) else ""
    return {
        "round_num": data.get("round", data.get("round_num", "")),
        "timestamp": data.get("timestamp", ""),
        "platform": data.get("platform") or default_platform,
        "agent_name": data.get("agent_name", ""),
        "action_type": data.get("action_type", ""),
        "content": content,
        "success": data.get("success", True),
    }


def collect_rows(simulation_id):
    """Stream both platform files → (rows, stats). A single bad line is skipped, not fatal."""
    rows = []
    total = 0
    parsed = 0
    for path, default_platform in _platform_files(simulation_id):
        with open(path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                total += 1
                try:
                    data = json.loads(line)
                except json.JSONDecodeError:
                    continue  # ponytail: skip the one corrupt line, keep the count honest
                parsed += 1
                # keep only real agent actions; event/log lines (round_start/end,
                # simulation_start/end) carry event_type and no action_type -> skip them
                if not data.get("action_type"):
                    continue
                rows.append(_row_from_data(data, default_platform))
    stats = {"total_lines": total, "parsed": parsed, "written": len(rows),
             "events_skipped": parsed - len(rows)}
    return rows, stats


def build_xlsx(rows, stats):
    """Build an .xlsx in memory and return a BytesIO ready for send_file."""
    from openpyxl import Workbook
    from openpyxl.cell.cell import ILLEGAL_CHARACTERS_RE

    def cell(v):
        # openpyxl rejects XML control chars that agent content may contain
        return ILLEGAL_CHARACTERS_RE.sub("", v) if isinstance(v, str) else v

    wb = Workbook()
    ws = wb.active
    ws.title = "posts"
    ws.append([
        f"reconciliation: total_lines={stats['total_lines']} "
        f"parsed={stats['parsed']} written={stats['written']}"
    ])
    ws.append(COLUMNS)
    for r in rows:
        ws.append([cell(r[c]) for c in COLUMNS])

    buf = io.BytesIO()
    wb.save(buf)
    buf.seek(0)
    return buf


def build_html(rows, stats, simulation_id):
    """Build a self-contained HTML feed (inline CSS, content escaped as text)."""
    cards = []
    for r in rows:
        ok = "ok" if r["success"] else "FAIL"
        meta = " · ".join(escape(str(x)) for x in [
            f"#{r['round_num']}", r["platform"], r["agent_name"],
            r["action_type"], r["timestamp"], ok,
        ])
        cards.append(
            '<div class="card"><div class="meta">' + meta + '</div>'
            '<div class="content">' + escape(str(r["content"])) + '</div></div>'
        )

    header = (
        f"simulation {escape(str(simulation_id))} — "
        f"total_lines={stats['total_lines']} · parsed={stats['parsed']} · written={stats['written']}"
    )
    return (
        "<!doctype html><html><head><meta charset=\"utf-8\">"
        f"<title>simulation {escape(str(simulation_id))} export</title><style>"
        "body{font-family:system-ui,Segoe UI,Arial,sans-serif;background:#f4f5f7;margin:0;padding:24px;color:#1a1a1a}"
        ".recon{position:sticky;top:0;background:#1a1a1a;color:#fff;padding:10px 14px;border-radius:8px;margin-bottom:16px;font-size:13px}"
        ".card{background:#fff;border:1px solid #e2e4e8;border-radius:8px;padding:12px 14px;margin:0 0 12px;max-width:780px}"
        ".meta{color:#667;font-size:12px;margin-bottom:6px}"
        ".content{white-space:pre-wrap;word-break:break-word;line-height:1.5}"
        "</style></head><body>"
        f"<div class=\"recon\">{header}</div>"
        + "".join(cards) +
        "</body></html>"
    )


if __name__ == "__main__":
    # ponytail: one self-check — escaping must defang <script>, reconciliation must count.
    rows = [_row_from_data({
        "round": 1, "timestamp": "t", "platform": "twitter",
        "agent_name": "A", "action_type": "CREATE_POST", "success": True,
        "action_args": {"content": "<script>alert(1)</script>"},
    }, "twitter")]
    html = build_html(rows, {"total_lines": 2, "parsed": 1, "written": 1}, "sim_demo")
    assert "<script>alert(1)</script>" not in html, "content not escaped!"
    assert "&lt;script&gt;" in html, "expected escaped marker missing"
    assert "written=1" in html
    print("post_exporter self-check OK")
