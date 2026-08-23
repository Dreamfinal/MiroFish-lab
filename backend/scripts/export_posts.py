"""Write a simulation's posts to <out_dir>/<sim>_posts.{html,xlsx}.

Reusable by watch-export.ps1. Imports post_exporter directly (always uses current code,
no dependency on the running backend having reloaded). Run from the backend/ dir.

Usage: python scripts/export_posts.py <simulation_id> [out_dir]
"""
import os
import sys

from app.services.post_exporter import collect_rows, build_xlsx, build_html

sim = sys.argv[1]
out_dir = sys.argv[2] if len(sys.argv) > 2 else os.path.join("..", "exports")
os.makedirs(out_dir, exist_ok=True)

rows, stats = collect_rows(sim)
html_path = os.path.join(out_dir, f"{sim}_posts.html")
xlsx_path = os.path.join(out_dir, f"{sim}_posts.xlsx")
with open(html_path, "w", encoding="utf-8") as f:
    f.write(build_html(rows, stats, sim))
with open(xlsx_path, "wb") as f:
    f.write(build_xlsx(rows, stats).getvalue())

print(f"{stats} -> {html_path}")
