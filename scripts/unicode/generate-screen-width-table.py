#!/usr/bin/env python3
"""
generate-screen-width-table.py: build the table of the cells a character takes on a terminal, which the writer of the
screen module reads (docs/rearchitecture/DESIGN-screen-facility.md section 5.6, row I11), from Unicode Character Database
data.

    python scripts/unicode/generate-screen-width-table.py [--data data/unicode] [--out <file>] [--check]

Inputs (pinned, committed under data/unicode/, Unicode License: data/unicode/LICENSE-UNICODE.txt; provenance in
data/unicode/SOURCES.md):
  EastAsianWidth.txt   the East_Asian_Width property (UAX #11)
  UnicodeData.txt      the General_Category of each assigned code point

Output: src/WiseOwl.Cobol.Runtime/Screens/ScreenCellWidth.Table.cs, two sorted lists of code point ranges and the
version and SHA-256 of each input (ScreenCellWidthTests compares every code point of the table with the two files).

The rule, which the table only stores:
  two cells   East_Asian_Width W (Wide) or F (Fullwidth). The unassigned code points that the header of
              EastAsianWidth.txt gives the default W are wide too: a terminal draws a code point of a later Unicode
              version by the same default.
  no cell     General_Category Mn (nonspacing mark), Me (enclosing mark) or Cf (format), except U+00AD SOFT HYPHEN,
              which terminals draw as a hyphen; and the conjoining Hangul medial vowels and final consonants
              (U+1160..U+11FF, U+D7B0..U+D7FF), which a terminal draws in the cells of the leading consonant.
  one cell    every other code point.
A code point of both rules takes no cell: a combining mark of East Asian width W, such as U+3099.

With --check nothing is written: the exit code is 1 when the committed table differs from what the inputs give.

Unicode data only. Nothing here reads or embeds ISO/IEC text.
"""
from __future__ import annotations

import argparse
import hashlib
import os
import re
import sys
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

LAST = 0x10FFFF
DEFAULT_OUT = "src/WiseOwl.Cobol.Runtime/Screens/ScreenCellWidth.Table.cs"

# "The unassigned code points in the following blocks default to "W"" and "All undesignated code points in Planes 2 and
# 3 ... default to "W"": the header of EastAsianWidth.txt. The lines of the file override them.
DEFAULT_WIDE = [(0x3400, 0x4DBF), (0x4E00, 0x9FFF), (0xF900, 0xFAFF), (0x20000, 0x2FFFD), (0x30000, 0x3FFFD)]

ZERO_CATEGORIES = {"Mn", "Me", "Cf"}
SOFT_HYPHEN = 0x00AD
CONJOINING_JAMO = [(0x1160, 0x11FF), (0xD7B0, 0xD7FF)]

EAW_RE = re.compile(r"^([0-9A-Fa-f]{4,6})(?:\.\.([0-9A-Fa-f]{4,6}))?\s*;\s*(\w+)")


def sha256(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def east_asian_width(path: str) -> tuple[str, bytearray]:
    """The version of the file's first line and, for each code point, 1 when its East_Asian_Width is W or F."""
    wide = bytearray(LAST + 1)
    for lo, hi in DEFAULT_WIDE:
        for cp in range(lo, hi + 1):
            wide[cp] = 1
    with open(path, encoding="utf-8") as f:
        first = f.readline()
        m = re.search(r"EastAsianWidth-(\d+\.\d+\.\d+)\.txt", first)
        if not m:
            raise SystemExit(f"{path}: no version in the first line: {first.strip()}")
        version = m.group(1)
        seen = 0
        for raw in f:
            m = EAW_RE.match(raw)
            if not m:
                if raw.strip() and not raw.startswith("#"):
                    raise SystemExit(f"{path}: line not understood: {raw.strip()}")
                continue
            value = m.group(3)
            if value not in ("A", "F", "H", "N", "Na", "W"):
                raise SystemExit(f"{path}: unknown East_Asian_Width value {value}")
            lo = int(m.group(1), 16)
            hi = int(m.group(2), 16) if m.group(2) else lo
            for cp in range(lo, hi + 1):
                wide[cp] = 1 if value in ("W", "F") else 0
            seen += 1
    if seen == 0:
        raise SystemExit(f"{path}: no property line")
    return version, wide


def zero_width(path: str) -> bytearray:
    """For each code point, 1 when it takes no cell."""
    zero = bytearray(LAST + 1)
    first_of_range = None
    with open(path, encoding="utf-8") as f:
        for raw in f:
            fields = raw.rstrip("\n").split(";")
            if len(fields) < 3:
                continue
            cp, name, category = int(fields[0], 16), fields[1], fields[2]
            if name.endswith(", First>"):
                first_of_range = cp
                continue
            lo = cp
            if name.endswith(", Last>"):
                lo, first_of_range = first_of_range, None
            if category in ZERO_CATEGORIES:
                for at in range(lo, cp + 1):
                    zero[at] = 1
    zero[SOFT_HYPHEN] = 0
    for lo, hi in CONJOINING_JAMO:
        for cp in range(lo, hi + 1):
            zero[cp] = 1
    return zero


def ranges(flags: bytearray) -> list[tuple[int, int]]:
    out = []
    cp = 0
    while cp <= LAST:
        if not flags[cp]:
            cp += 1
            continue
        lo = cp
        while cp <= LAST and flags[cp]:
            cp += 1
        out.append((lo, cp - 1))
    return out


def array(name: str, summary: str, items: list[tuple[int, int]]) -> list[str]:
    lines = [f"    /// <summary>{summary}</summary>", f"    private static ReadOnlySpan<int> {name} =>", "    ["]
    for i in range(0, len(items), 6):
        lines.append("        " + " ".join(f"0x{lo:04X}, 0x{hi:04X}," for lo, hi in items[i:i + 6]))
    lines.append("    ];")
    return lines


def render(version: str, hashes: dict[str, str], wide: list[tuple[int, int]], zero: list[tuple[int, int]]) -> str:
    lines = [
        "// <auto-generated>",
        "// Generated by scripts/unicode/generate-screen-width-table.py. DO NOT EDIT; run the script again.",
        f"// Source: data/unicode/EastAsianWidth.txt and data/unicode/UnicodeData.txt, Unicode {version}. The rule the table",
        "// stores is in ScreenCellWidth.cs; ScreenCellWidthTests compares every code point with the two files.",
        "// </auto-generated>",
        "namespace WiseOwl.Cobol.Runtime.Screens;",
        "",
        "internal static partial class ScreenCellWidth",
        "{",
        "    /// <summary>The version of the Unicode Character Database the table is made from.</summary>",
        f"    internal const string UnicodeVersion = \"{version}\";",
        "",
        "    /// <summary>The SHA-256 of data/unicode/EastAsianWidth.txt as the generator read it.</summary>",
        f"    internal const string EastAsianWidthSha256 = \"{hashes['EastAsianWidth.txt']}\";",
        "",
        "    /// <summary>The SHA-256 of data/unicode/UnicodeData.txt as the generator read it.</summary>",
        f"    internal const string UnicodeDataSha256 = \"{hashes['UnicodeData.txt']}\";",
        "",
    ]
    lines += array("Wide", "The code points of two cells: first and last of each range, in order.", wide)
    lines.append("")
    lines += array("Zero", "The code points of no cell: first and last of each range, in order.", zero)
    lines.append("}")
    return "\n".join(lines) + "\n"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--data", default="data/unicode")
    ap.add_argument("--out", default=DEFAULT_OUT)
    ap.add_argument("--check", action="store_true", help="write nothing; exit 1 when the committed table differs")
    args = ap.parse_args()
    ensure_utf8()

    p_eaw = os.path.join(args.data, "EastAsianWidth.txt")
    p_ucd = os.path.join(args.data, "UnicodeData.txt")
    for p in (p_eaw, p_ucd):
        if not os.path.exists(p):
            raise SystemExit(f"missing input {p}: see data/unicode/SOURCES.md for the pinned URLs")

    version, wide_flags = east_asian_width(p_eaw)
    zero_flags = zero_width(p_ucd)
    for cp in range(LAST + 1):
        if zero_flags[cp]:
            wide_flags[cp] = 0
    wide, zero = ranges(wide_flags), ranges(zero_flags)
    text = render(version, {"EastAsianWidth.txt": sha256(p_eaw), "UnicodeData.txt": sha256(p_ucd)}, wide, zero)

    if args.check:
        with open(args.out, encoding="utf-8", newline="") as f:
            committed = f.read().replace("\r\n", "\n")
        if committed != text:
            print(f"=== SCREEN WIDTH TABLE: RED: {args.out} differs from what the inputs give; run the generator ===")
            return 1
        print(f"=== SCREEN WIDTH TABLE: GREEN: Unicode {version}, {len(wide)} wide ranges, {len(zero)} zero-width ranges ===")
        return 0
    with open(args.out, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print(f"wrote {args.out}: Unicode {version}, {len(wide)} wide ranges ({sum(h - l + 1 for l, h in wide)} code points), "
          f"{len(zero)} zero-width ranges ({sum(h - l + 1 for l, h in zero)} code points)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
