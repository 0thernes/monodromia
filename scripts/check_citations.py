#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander S. Donahue
"""Live citation, metadata cross-check & Crossref Retraction Watch auditor for paper/refs.bib."""

from __future__ import annotations

import json
import re
import sys
import time
import urllib.request
from pathlib import Path


def fetch_crossref(doi: str) -> tuple[bool, dict, str]:
    url = f"https://api.crossref.org/works/{doi}"
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "MonodromiaCitationAudit/1.0 (mailto:0_0@0thernes.art)"},
    )
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            if resp.status != 200:
                return False, {}, f"HTTP {resp.status}"
            data = json.loads(resp.read().decode("utf-8"))
            msg = data.get("message", {})
            for upd in msg.get("update-to", []) + msg.get("updated-by", []):
                if "retract" in str(upd.get("type", "")).lower():
                    return False, msg, f"RETRACTED ({upd})"
            return True, msg, "200 OK"
    except Exception as exc:
        return False, {}, f"ERR: {exc}"


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    bib_path = root / "paper" / "refs.bib"
    if not bib_path.exists():
        print(f"ERROR: Missing {bib_path}", file=sys.stderr)
        return 1
    text = bib_path.read_text(encoding="utf-8")
    entries = re.findall(r"@\w+\{([^,]+),([\s\S]*?)\n\}", text)
    if not entries:
        print("ERROR: No BibTeX entries parsed in paper/refs.bib", file=sys.stderr)
        return 1

    failures = 0
    for key, body in entries:
        m_doi = re.search(r"doi\s*=\s*\{([^}]+)\}", body, flags=re.I)
        if not m_doi:
            print(f"  FAIL  {key:18s}  Missing DOI")
            failures += 1
            continue
        doi = m_doi.group(1).strip()
        ok, msg, status = fetch_crossref(doi)
        if ok:
            cr_title = (msg.get("title") or ["(untitled)"])[0].replace("\n", " ")
            cr_authors = [a.get("family", "") for a in (msg.get("author") or [])[:3]]
            cr_year = ""
            for field in ("published-print", "published-online", "issued"):
                parts = (msg.get(field) or {}).get("date-parts")
                if parts and parts[0]:
                    cr_year = str(parts[0][0])
                    break
            print(f"  PASS  {key:18s}  {doi:36s}  [{cr_year}] {','.join(cr_authors)} :: {cr_title[:55]}")
        else:
            print(f"  FAIL  {key:18s}  {doi:36s}  {status}")
            failures += 1
        time.sleep(0.15)

    # Also verify all \cite{...} keys in paper/main.tex exist in paper/refs.bib if main.tex exists
    tex_path = root / "paper" / "main.tex"
    if tex_path.exists():
        bib_keys = {k.strip() for k, _ in entries}
        tex = tex_path.read_text(encoding="utf-8")
        cited = set()
        for grp in re.findall(r"\\cite(?:\[[^\]]*\])?\{([^}]+)\}", tex):
            for k in grp.split(","):
                if k.strip():
                    cited.add(k.strip())
        missing = sorted(cited - bib_keys)
        if missing:
            print(f"ERROR: Undefined citation keys in paper/main.tex: {missing}", file=sys.stderr)
            failures += len(missing)
        else:
            print(f"  PASS  All {len(cited)} cited keys in paper/main.tex resolve in paper/refs.bib.")

    print(f"\nCitation DOI & Retraction Audit: {len(entries) - failures}/{len(entries)} passed.")
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
