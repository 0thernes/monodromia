#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander S. Donahue
"""Guard ensuring verbatim #print axioms lines in README.md match results/lean_axioms.txt."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ALLOWED = {"propext", "Classical.choice", "Quot.sound"}


def parse_axioms(text: str) -> dict[str, set[str]]:
    # Collapse Lean's wrapped multi-line `[propext,\n Classical.choice,\n Quot.sound]`
    collapsed = re.sub(r",\s*\n\s*", ", ", text)
    out: dict[str, set[str]] = {}
    for line in collapsed.splitlines():
        line = line.strip()
        if not line:
            continue
        m1 = re.match(r"^'([^']+)' depends on axioms: \[([^\]]*)\]$", line)
        m2 = re.match(r"^'([^']+)' does not depend on any axioms$", line)
        if m1:
            used = {t.strip() for t in m1.group(2).split(",") if t.strip()}
            out[m1.group(1)] = used
        elif m2:
            out[m2.group(1)] = set()
    return out


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    audit_file = root / "results" / "lean_axioms.txt"
    readme_file = root / "README.md"
    if not audit_file.exists():
        print(f"ERROR: Missing {audit_file}", file=sys.stderr)
        return 1
    audit_map = parse_axioms(audit_file.read_text(encoding="utf-8"))
    if len(audit_map) < 90:
        print(f"ERROR: Expected >= 90 audited declarations, got {len(audit_map)}", file=sys.stderr)
        return 1
    for decl, used in audit_map.items():
        if not used.issubset(ALLOWED):
            print(f"ERROR: Forbidden axioms {used - ALLOWED} in {decl}", file=sys.stderr)
            return 1
    readme_map = parse_axioms(readme_file.read_text(encoding="utf-8"))
    if len(readme_map) < 9:
        print(f"ERROR: Expected >= 9 headline #print axioms lines in README.md, got {len(readme_map)}", file=sys.stderr)
        return 1
    for decl, used in readme_map.items():
        if decl not in audit_map:
            print(f"ERROR: README cites unknown declaration {decl}", file=sys.stderr)
            return 1
        if audit_map[decl] != used:
            print(f"ERROR: README axiom mismatch for {decl}: README={used} vs audit={audit_map[decl]}", file=sys.stderr)
            return 1
    print(f"PASS: {len(audit_map)} audited Lean declarations strictly in {sorted(ALLOWED)}; {len(readme_map)} README headline lines match verbatim.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
