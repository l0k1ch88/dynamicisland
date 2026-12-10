#!/usr/bin/env python3
"""seed-tasks.py - add task specs (docs/tasks/T-*.md) to the board, reading their header lines (stdlib only).

    python scripts/agents/seed-tasks.py docs/tasks/T-0*.md [--dry-run]

Run it from the repo checkout that owns the board (it calls board.py next to this file). A spec's header is:
    # T-004 Title
    Agent: claude | Depends on: T-001, T-002 | Phase: 0 | Prio: 5 | Owns: `glob`, `glob`
    Subagents: ...
    Accept: <shell command that exits 0 when the task is done>
Tasks that are already on the board are skipped, so it is safe to run again. Specs must be on main before agents run:
they read them from there. The script never changes an existing task.
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

BOARD = Path(__file__).resolve().parent / "board.py"
sys.stdout.reconfigure(encoding="utf-8") if hasattr(sys.stdout, "reconfigure") else None


def parse(path):
    lines = path.read_text(encoding="utf-8-sig").splitlines()  # -sig: tolerate a byte order mark
    m = re.match(r"#\s+(T-\d+)\s+(.+)", lines[0] if lines else "")
    if not m:
        raise ValueError(f"{path}: first line must be '# T-NNN Title'")
    tid, title = m.group(1), m.group(2).strip()
    head = next((l for l in lines[:6] if l.startswith("Agent:")), None)
    if head is None:
        raise ValueError(f"{path}: no 'Agent:' header line")
    fields = {}
    known = {"agent", "depends on", "phase", "prio", "owns"}
    for part in re.split(r"\s\|\s", head):
        k, _, v = part.partition(":")
        k = k.strip().lower()
        if k not in known:  # a misspelt key (for example 'Depends:') must not silently drop its value
            raise ValueError(f"{path}: unknown header key {k!r}; use one of {sorted(known)}")
        fields[k] = v.strip()
    deps = [] if fields.get("depends on", "none").lower().startswith("none") else re.findall(r"T-\d+", fields["depends on"])
    owns = re.findall(r"`([^`]+)`", fields.get("owns", ""))
    accept = next((l[len("Accept:"):].strip() for l in lines[:8] if l.startswith("Accept:")), "")
    if not owns:
        raise ValueError(f"{path}: no backticked globs in 'Owns:'")
    if not accept:
        raise ValueError(f"{path}: no 'Accept:' line")
    return {"id": tid, "title": title, "agent": (fields.get("agent") or "any").split()[0], "deps": deps, "owns": owns,
            "prio": (fields.get("prio") or "5").split()[0], "accept": accept, "spec": path.as_posix()}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("specs", nargs="+", type=Path)
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()
    try:
        tasks = sorted((parse(p) for p in a.specs if p.name != "_TEMPLATE.md"), key=lambda t: t["id"])
    except ValueError as e:
        sys.exit(f"seed-tasks: {e}")
    ids = {t["id"] for t in tasks}
    for t in tasks:
        for d in t["deps"]:
            if d not in ids:
                print(f"note: {t['id']} depends on {d}, which is not in this run (fine if it is already on the board)")
    added = skipped = 0
    for t in tasks:
        cmd = [sys.executable, str(BOARD), "add", t["id"], "--title", t["title"], "--agent", t["agent"],
               "--prio", t["prio"], "--spec", t["spec"], "--accept", t["accept"]]
        if t["deps"]:
            cmd += ["--deps", *t["deps"]]
        cmd += ["--owns", *t["owns"]]
        if a.dry_run:
            print(f"{t['id']} [{t['agent']} prio {t['prio']}] deps={','.join(t['deps']) or '-'} owns={len(t['owns'])} :: {t['title']}")
            continue
        r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
        if r.returncode == 0:
            added += 1
            print(f"added {t['id']}")
        elif r.returncode == 5:  # board.py: already exists
            skipped += 1
            print(f"skip  {t['id']} (already on the board)")
        else:
            sys.exit(f"seed-tasks: {t['id']} failed: {(r.stderr or r.stdout).strip()}")
    if not a.dry_run:
        print(f"{added} added, {skipped} skipped")


if __name__ == "__main__":
    main()
