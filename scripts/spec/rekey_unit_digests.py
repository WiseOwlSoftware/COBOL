#!/usr/bin/env python3
"""RE-KEY THE STORED UNIT DISPOSITIONS WHEN A UNIT'S KEY CHANGES (kb/Work PB6830), mechanically.

`text_units.digest` keys a unit; PB6830 changed the key of the units that `norm` could not tell apart (a row of symbols,
two rows that differ by a symbol or a letter's case). Every record that holds such a key (a manifest entry of a unit of
unnumbered text, a refuter record of it) is re-keyed here: the unit is found by its clause and label, its old key is the
`norm`-only digest the stored record holds, and the entry takes the unit's key now and its order among the clause's units
of that key. Nothing else is touched. Report-only without `--write`; every re-key is printed.

    python scripts/spec/rekey_unit_digests.py [--write]
    Its cases: scripts/selftests/spec/text_units/test_text_units.py
"""
from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import extract_rule_catalog as erc  # noqa: E402
import spec_pdf  # noqa: E402
import text_units  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402
from cite import norm  # noqa: E402

REPO = pathlib.Path(__file__).resolve().parents[2]
EDITIONS = (1985, 2002, 2023)


def norm_only(text: str) -> str:
    """The key a unit had before PB6830: the digest of its `cite.norm` form alone."""
    return hashlib.sha1(norm(text.replace("\\", "")).encode("utf-8")).hexdigest()[:12]


def rekeys(units: dict[str, list]) -> dict[tuple[str, str], tuple[str, str, int]]:
    """(clause, unit label) => (old digest, new digest, new order) of each unit whose key moved."""
    out = {}
    for clause, us in units.items():
        for u, order in text_units.keyed(us):
            if (old := norm_only(u.text)) != u.digest:
                out[clause, u.label] = (old, u.digest, order)
    return out


def _jsonl(path: pathlib.Path) -> list[dict]:
    return [json.loads(ln) for ln in path.read_text(encoding="utf-8").splitlines() if ln.strip()]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--write", action="store_true")
    args = ap.parse_args()
    for edition in EDITIONS:
        lines = spec_pdf.markdown(edition).read_text(encoding="utf-8").splitlines()
        units, _row_id, _measured = erc.manifest_units(edition, lines)
        moved = rekeys(units)
        manifest = erc.UNHARVESTED_OF[edition]
        raw = json.loads(manifest.read_text(encoding="utf-8"))
        blocks = raw.get(erc.PARAGRAPH_BLOCKS, {})
        done = 0
        for clause, info in blocks.items():
            if clause.startswith("_"):
                continue
            for e in info.get("units", []):
                if (m := moved.get((clause, e.get("unit")))) and e.get("digest") == m[0]:
                    print(f"{edition} {clause} {e['unit']}: digest {m[0]} order {e.get('order', 0)} -> {m[1]} order {m[2]}")
                    e["digest"], e["order"] = m[1], m[2]
                    done += 1
        if args.write:
            for path in sorted((REPO / "docs" / "rearchitecture" / f"spec-dispositions-{edition}").glob("*.jsonl")):
                recs, touched = _jsonl(path), False
                for r in recs:
                    if (m := moved.get((r.get("clause"), r.get("unit")))) and r.get("digest") == m[0]:
                        r["digest"], touched = m[1], True
                if touched:
                    path.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in recs),
                                    encoding="utf-8", newline="\n")
                    print(f"  refuter records re-keyed: {path.name}")
        print(f"{edition}: {done} entries re-keyed ({len(moved)} units moved)")
        if args.write and done:
            manifest.write_text(json.dumps(raw, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
