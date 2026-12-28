#!/usr/bin/env python3
"""
generate-collation-table.py — build Wise Owl COBOL's DERIVED collation tables from Unicode CLDR / UCA data.

    python scripts/collation/generate-collation-table.py [--data data/unicode] [--out src/WiseOwl.Cobol.Runtime/Collation/Data]

It writes one table per row of TABLES, all in the one format the runtime reads:

  root-collation   the CLDR ROOT collation, the base of every locale's collation (CollationTable.Root)
  ducet-3.1.1      the DUCET of UCA 3.1.1  — ISO/IEC 14651's ISO14651_2002_TABLE1, the default ordering table of COBOL 2002
  ducet-6.0.0      the DUCET of UCA 6.0.0  — ISO14651_2010_TABLE1, the default ordering table of COBOL 2014
  ducet-13.0.0     the DUCET of UCA 13.0.0 — ISO14651_2020_TABLE1, the default ordering table of COBOL 2023

UTS #10, "Synchronization with ISO/IEC 14651" (its table "UCA and ISO/IEC 14651"), states which version of the UCA each
named ISO table belongs to, and that the two tables of a pair "are constructed with a common tool, to guarantee identical
default (or tailorable) weight assignments", the ISO one "with the Shifted option for variable weighting". A later COBOL
edition that names a later table is one more row of TABLES and one more directory of inputs.

Inputs (all pinned, all committed under data/unicode/, all under the Unicode License — data/unicode/LICENSE-UNICODE.txt;
SOURCES.md there gives each file's origin). Every table is built from its OWN version's files:
  allkeys.txt        the DUCET. For the DUCET tables, the weights and the variable marking; for the root, the @version
                     cross-check (a mismatch with allkeys_CLDR.txt aborts, so the two sources can never drift silently)
                     and the variable marking, which reaches into the CLDR symbol group (the runtime's MaxVariable.Ducet).
                     Its @implicitweights lines name the siniform scripts of the version and their bases (UTS #10
                     section 10.1.3); a version without such lines has none
  allkeys_CLDR.txt   root only: the CLDR ROOT collation in DUCET format (cldr/common/uca, release tag in SOURCES.md)
  UnicodeData.txt    canonical combining classes (field 3) → the NON-STARTER set the runtime needs for canonical
                     reordering / discontiguous contractions; canonical decomposition mappings (field 5) → the
                     runtime's OWN NFD (so canonical equivalence never depends on the host's Unicode version); the
                     ASSIGNED code points of the siniform blocks; root only: the DECIMAL DIGITS (General_Category Nd,
                     field 2; digit value, field 6) → the runs of ten the runtime's `numericOrdering` reads a number from
                     (UTS #35 Part 5: "any sequence of Decimal Digits (General_Category = Nd) is sorted at a primary
                     level with its numeric value")
  PropList.txt       Unified_Ideograph → the Han implicit-weight sets. Unicode 3.1 has no such property: its CJK ideographs
                     are the ranges UnicodeData.txt names so
  Blocks.txt         the block boundaries the implicit weights and the rearrangement name
  FractionalUCA.txt  root only: the CLDR root's REORDERING GROUPS (UTS #35 Part 5, "Collation Reordering"): its `FDD1
                     xxxx` "first primary" markers partition the primary space into space / punct / symbol / currency /
                     digit and one group per script; read ONLY to assign every explicit mapping to its group — no
                     fractional weight is copied. The runtime uses the groups for `[reorder …]` and `[maxVariable …]`
  PropertyValueAliases.txt  root only: the Script property's long → short (ISO 15924) names, so a group is named by the
                     code a CLDR `[reorder]` uses ("Latn"), not by the marker's spelling ("LATIN")

Reordering groups and decimal-digit runs serve CLDR settings alone, which no ordering level of STANDARD-COMPARE has: a
DUCET table carries none.

Output, per table: <out>/<name>.bin (deflate-compressed; format documented in CollationTable.cs and README.md) and
        <out>/<name>.manifest.json (versions, input hashes, statistics — the drift test reads it)

⚖ LEGAL: this program never reads, copies or embeds ISO/IEC 14651 text or its Common Template Table. Every weight
comes from the Unicode data files above; the output is a DERIVED table (primaries are re-scaled by
PRIMARY_SHIFT so tailorings have room to insert between adjacent root primaries; the order is preserved exactly).
The Wise Owl COBOL conformance statement (verbatim): "Implements collation behavior
consistent with ISO/IEC 14651 through derived tables and CLDR/UCA data."

Element flags: bit 0 = variable (the source's `*` marking — in the CLDR root spaces and punctuation, the CLDR default
maxVariable=punct set; in a DUCET the symbols other than currency signs too); bit 1 = UPPERCASE case bit — set when the
tertiary weight is one of the DUCET uppercase variants 0008..000C (upper, wide upper, compat upper, font upper, circled
upper); what `[caseFirst upper]` reads. The runtime's TailoringRules.ParseElement applies the SAME tertiary rule to a
numeric .tailor element (CollationElement.IsUpperTertiary) — one rule, two languages, pinned by CollationTableTests.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import struct
import sys
import zlib
from collections import OrderedDict
from dataclasses import dataclass, field
from pathlib import Path
sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

FORMAT_VERSION = 4          # 4: + the last DUCET-variable primary of each group; 3: + the decimal-digit runs; 2: + reordering groups; element flags bit 1 = uppercase (case bit)
PRIMARY_SHIFT = 4          # stored primaries are the raw 16-bit CLDR values; the runtime shifts them left by this
MAGIC = b"CNCT"            # "Wise Owl COBOL Collation Table"

# A DUCET before UCA 6.2 writes a fourth weight, "computable" from the code point (UTS #10 section 3.6 of those versions);
# the Shifted option replaces it, so it is not read.
CE_RE = re.compile(r"\[([.*])([0-9A-Fa-f]{4})\.([0-9A-Fa-f]{4})\.([0-9A-Fa-f]{4})(?:\.[0-9A-Fa-f]{4,6})?\]")
LINE_RE = re.compile(r"^([0-9A-Fa-f]{4,6}(?:\s+[0-9A-Fa-f]{4,6})*)\s*;\s*((?:\[[.*][0-9A-Fa-f.]+\]\s*)+)(?:#.*)?$")
IMPLICIT_RE = re.compile(r"^@implicitweights\s+([0-9A-Fa-f]{4,6})\.\.([0-9A-Fa-f]{4,6});\s*([0-9A-Fa-f]{4})\s*(?:#.*)?$")


@dataclass(frozen=True)
class Table:
    """One table to build: its output name, the directory of its inputs under --data, and what is particular to it."""
    name: str
    directory: str
    cldr: bool = False                     # weights from allkeys_CLDR.txt, with reordering groups and digit runs
    named_ideographs: bool = False         # the ideographs are UnicodeData.txt's named ranges (no Unified_Ideograph property)
    rearranged: tuple = ()                 # [(first, last)] of the characters the version's algorithm swaps with the next
    corrected: dict = field(default_factory=dict)   # {cp: canonical decomposition} the DUCET has and UnicodeData.txt lacks


TABLES = (
    Table("root-collation", "", cldr=True),
    # UTS #10 revision 9 (UCA 3.1.1), section 3.1.3: "the Thai vowels เ through ไ and the Lao vowels ເ through ໄ" are
    # rearranged. Unicode Corrigendum #3 corrects the decomposition of U+F951, which Unicode 3.1's UnicodeData.txt gives as
    # U+96FB; the DUCET of UCA 3.1.1 weighs it as U+964B already.
    Table("ducet-3.1.1", "ducet/3.1.1", named_ideographs=True, rearranged=((0x0E40, 0x0E44), (0x0EC0, 0x0EC4)),
          corrected={0xF951: [0x964B]}),
    Table("ducet-6.0.0", "ducet/6.0.0"),
    Table("ducet-13.0.0", "ducet/13.0.0"),
)


def sha256(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def parse_allkeys(path: str):
    """→ (version, [(cps: tuple[int,...], ces: tuple[(p,s,t,var)...])...], [(first, last, base)] of @implicitweights)"""
    version = None
    entries = []
    siniform = []
    with open(path, encoding="utf-8") as f:
        for lineno, raw in enumerate(f, 1):
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("@version"):
                version = line.split()[1]
                continue
            if line.startswith("@implicitweights"):
                m = IMPLICIT_RE.match(line)
                if not m:
                    raise SystemExit(f"{path}:{lineno}: unrecognized line: {line[:80]}")
                siniform.append((int(m.group(1), 16), int(m.group(2), 16), int(m.group(3), 16)))
                continue
            if line.startswith("@"):
                raise SystemExit(f"{path}:{lineno}: a parameter this program does not know: {line[:80]}")
            m = LINE_RE.match(line)
            if not m:
                raise SystemExit(f"{path}:{lineno}: unrecognized line: {line[:80]}")
            cps = tuple(int(x, 16) for x in m.group(1).split())
            ces = tuple((int(p, 16), int(s, 16), int(t, 16), v == "*") for v, p, s, t in CE_RE.findall(m.group(2)))
            if not ces:
                raise SystemExit(f"{path}:{lineno}: no collation elements: {line[:80]}")
            entries.append((cps, ces))
    if version is None:
        raise SystemExit(f"{path}: no @version line")
    return version, entries, siniform


def parse_unicode_data(path: str, corrected: dict):
    """→ (ccc: {cp: ccc≠0},
         digits: {cp: decimal digit value} of the General_Category=Nd code points,
         assigned_ranges: [(first,last)] covering every assigned code point,
         nfd: {cp: [cp...]} — the FULL canonical decomposition (recursively expanded, canonically reordered) of every
         code point with a canonical decomposition mapping: field 5 without a <compatibility> tag. Hangul syllables
         are algorithmic and excluded.)"""
    ccc = {}
    assigned = []
    direct = {}
    digits = {}
    pending_first = None
    with open(path, encoding="utf-8") as f:
        for raw in f:
            fields = raw.rstrip("\r\n").split(";")
            if len(fields) < 6:
                continue
            cp = int(fields[0], 16)
            name = fields[1]
            c = int(fields[3])
            if name.endswith(", First>"):
                pending_first = cp
                continue
            if name.endswith(", Last>"):
                assigned.append((pending_first, cp))
                pending_first = None
                continue
            assigned.append((cp, cp))
            if c:
                ccc[cp] = c
            if fields[2] == "Nd":
                digits[cp] = int(fields[6])   # field 6: decimal digit value
            d = fields[5]
            if d and not d.startswith("<"):
                direct[cp] = [int(x, 16) for x in d.split()]
    assigned.sort()
    # coalesce
    merged = []
    for a, b in assigned:
        if merged and a <= merged[-1][1] + 1:
            merged[-1] = (merged[-1][0], max(merged[-1][1], b))
        else:
            merged.append((a, b))

    def expand(cp, depth=0):
        if depth > 8:
            raise SystemExit(f"canonical decomposition of U+{cp:04X} does not terminate")
        if cp not in direct:
            return [cp]
        out = []
        for d in direct[cp]:
            out.extend(expand(d, depth + 1))
        return out

    def reorder(cps):
        # Canonical Ordering Algorithm (The Unicode Standard §3.11): stable-sort every maximal run of non-starters by ccc.
        cps = list(cps)
        i = 0
        while i < len(cps):
            if ccc.get(cps[i], 0) == 0:
                i += 1
                continue
            j = i
            while j < len(cps) and ccc.get(cps[j], 0) != 0:
                j += 1
            cps[i:j] = sorted(cps[i:j], key=lambda x: ccc[x])   # Python's sort is stable
            i = j
        return cps

    direct.update(corrected)
    nfd = {cp: reorder(expand(cp)) for cp in direct}
    return ccc, digits, merged, nfd


def decimal_digit_runs(digits):
    """[first cp of each run of ten General_Category=Nd code points with decimal digit values 0..9] — the Unicode Standard
    (§4.6, "Numeric Value") encodes every decimal digit set that way; checked, not assumed."""
    digit_runs = []
    for cp in sorted(digits):
        if digits[cp] != 0:
            continue
        if any(digits.get(cp + k) != k for k in range(10)):
            raise SystemExit(f"U+{cp:04X}: a decimal digit zero not followed by the digit values 1..9")
        digit_runs.append(cp)
    covered = {cp + k for cp in digit_runs for k in range(10)}
    if covered != set(digits):
        raise SystemExit("a General_Category=Nd code point lies outside every run of ten digits 0..9")
    return digit_runs


def parse_ranges_file(path: str, prop: str | None = None):
    """Blocks.txt (prop=None → {name: (first,last)}) or PropList.txt (prop given → [(first,last)])."""
    out = {} if prop is None else []
    rng = re.compile(r"^([0-9A-Fa-f]{4,6})(?:\.\.([0-9A-Fa-f]{4,6}))?\s*;\s*([^#]+?)\s*(?:#.*)?$")
    with open(path, encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            m = rng.match(line)
            if not m:
                continue
            first = int(m.group(1), 16)
            last = int(m.group(2), 16) if m.group(2) else first
            name = m.group(3).strip()
            if prop is None:
                out[name] = (first, last)
            elif name == prop:
                out.append((first, last))
    return out


def intersect(ranges_a, ranges_b):
    out = []
    for a0, a1 in ranges_a:
        for b0, b1 in ranges_b:
            lo, hi = max(a0, b0), min(a1, b1)
            if lo <= hi:
                out.append((lo, hi))
    out.sort()
    return out


def subtract(ranges, holes):
    out = []
    for a0, a1 in ranges:
        cur = [(a0, a1)]
        for h0, h1 in holes:
            nxt = []
            for c0, c1 in cur:
                if h1 < c0 or h0 > c1:
                    nxt.append((c0, c1))
                    continue
                if c0 < h0:
                    nxt.append((c0, h0 - 1))
                if h1 < c1:
                    nxt.append((h1 + 1, c1))
            cur = nxt
        out.extend(cur)
    out.sort()
    return out


def implicit_ranges(blocks, unified, assigned, siniform):
    """UTS #10, "Computing Implicit Weights" (Table 16 of revision 53). Kind 0 = siniform (AAAA = base,
    BBBB = (cp − subtract) | 0x8000); kind 1 = core Han (AAAA = 0xFB40 + (cp >> 15)); kind 2 = other Han
    (0xFB80 + (cp >> 15)). Everything else is 'unassigned/other' (0xFBC0 + (cp >> 15)) and needs no range.
    The siniform rows are the version's @implicitweights lines, whose ranges of one base count from the lowest of them
    ("Assigned code points in Block=…"); the Han bases are the same in every version since UCA 3.1.1."""
    def block(name):
        if name not in blocks:
            raise SystemExit(f"Blocks.txt: block '{name}' not found — the implicit weights name it")
        return [blocks[name]]

    out = []
    for first, last, base in siniform:
        start = min(f for f, _, b in siniform if b == base)
        for lo, hi in intersect([(first, last)], assigned):
            out.append((lo, hi, base, start, 0))
    core_blocks = block("CJK Unified Ideographs") + block("CJK Compatibility Ideographs")
    core = intersect(unified, core_blocks)
    other = subtract(unified, core)
    for lo, hi in core:
        out.append((lo, hi, 0xFB40, 0, 1))
    for lo, hi in other:
        out.append((lo, hi, 0xFB80, 0, 2))
    out.sort()
    return out


def parse_named_ideographs(path: str):
    """The CJK ideograph ranges UnicodeData.txt names "<CJK Ideograph…, First>" .. ", Last>" → [(first, last)]: what UTS
    #10 calls "CJK Ideograph" and "CJK Ideograph Extension A/B" in UCA 3.1.1."""
    out, first = [], None
    with open(path, encoding="utf-8") as f:
        for raw in f:
            code, name = raw.split(";")[:2]
            if name.startswith("<CJK Ideograph") and name.endswith(", First>"):
                first = int(code, 16)
            elif name.startswith("<CJK Ideograph") and name.endswith(", Last>"):
                out.append((first, int(code, 16)))
    return out


def rearranged_pairs(entries, vowels, blocks):
    """The contractions that carry UCA 3.1.1's rearrangement (UTS #10 revision 9, S1.2: "If any character has the
    Logical_Order_Exception property … swap it and the succeeding character") → [(cps, ces)]: a Thai or Lao prevowel and
    any character of its own block weigh as that character and then the prevowel. Later versions of the DUCET list such
    pairs themselves, for the consonants. A prevowel before a character of another block, which is no Thai or Lao
    spelling, keeps its written order."""
    single = {cps[0]: ces for cps, ces in entries if len(cps) == 1}
    out = []
    for first, last in vowels:
        for vowel in range(first, last + 1):
            lo, hi = next(b for b in blocks.values() if b[0] <= vowel <= b[1])
            for cp in range(lo, hi + 1):
                if cp in single:
                    out.append(((vowel, cp), single[cp] + single[vowel]))
    return out


def refuse_open_table(name, entries, nfd, ccc, ranges):
    """The runtime walks a text without a combining mark as it is written, so a listed character shall weigh what its
    canonical decomposition weighs (UTS #10, "Canonical Decompositions"); a decomposable character shall be listed."""
    mapping = dict(entries)
    longest = max(map(len, mapping))

    def one(cp):
        if (cp,) in mapping:
            return mapping[(cp,)]
        for lo, hi, base, start, kind in ranges:
            if lo <= cp <= hi:
                a, b = (base, cp - start) if kind == 0 else (base + (cp >> 15), cp & 0x7FFF)
                break
        else:
            a, b = 0xFBC0 + (cp >> 15), cp & 0x7FFF
        return ((a, 0x20, 2, False), (b | 0x8000, 0, 0, False))

    def walk(cps):                          # UTS #10 S2.1: the longest match, then the unblocked non-starters
        out, rest = [], list(cps)
        while rest:
            n = next((k for k in range(min(longest, len(rest)), 1, -1) if tuple(rest[:k]) in mapping), 1)
            key, rest = tuple(rest[:n]), rest[n:]
            i = last = 0
            while i < len(rest) and ccc.get(rest[i], 0):
                c = ccc[rest[i]]
                if last < c and key + (rest[i],) in mapping:
                    key += (rest.pop(i),)
                    continue
                last = c
                i += 1
            out.extend(mapping[key] if len(key) > 1 else one(key[0]))
        return [ce for ce in out if any(ce[:3])]

    for cp, decomposition in nfd.items():
        if (cp,) not in mapping:
            raise SystemExit(f"{name}: U+{cp:04X} has a canonical decomposition and no mapping")
        if [ce for ce in mapping[(cp,)] if any(ce[:3])] != walk(decomposition):
            raise SystemExit(f"{name}: U+{cp:04X} does not weigh what its canonical decomposition weighs")


UPPER_TERTIARIES = frozenset(range(0x08, 0x0D))   # DUCET tertiary weights of the uppercase variants — the case bit


def _norm_name(n: str) -> str:
    return re.sub(r"[\s_\-]", "", n).upper()


def parse_property_value_aliases(path: str) -> dict:
    """PropertyValueAliases.txt → {normalized long/short script name: short ISO 15924 code}. Normalization is
    case-insensitive with spaces/underscores/hyphens removed — the FractionalUCA markers spell 'LATIN',
    'Meetei Mayek', 'SYLOTI_NAGRI'."""
    out = {}
    with open(path, encoding="utf-8") as f:
        for raw in f:
            line = raw.split("#")[0].strip()
            if not line.startswith("sc "):
                continue
            fields = [x.strip() for x in line.split(";")]
            if len(fields) < 3:
                continue
            short = fields[1]
            out[_norm_name(short)] = short
            for lname in fields[2:]:
                out[_norm_name(lname)] = short
    return out


def parse_fractional_uca(path: str):
    """FractionalUCA.txt → (markers: [(primary bytes tuple, marker name)] in file order,
                            firsts: {code point: primary bytes tuple of its FIRST collation element}).
    Only single-code-point mappings are recorded (a contraction takes its first code point's group). Nothing else
    of the fractional table is read or kept."""
    line_re = re.compile(r"^([0-9A-F]{4,6}(?: [0-9A-F]{4,6})*);\s*\[([^\]]*)\]")
    markers = []
    firsts = {}
    with open(path, encoding="utf-8") as f:
        for raw in f:
            m = line_re.match(raw)
            if not m:
                continue
            cps = m.group(1).split()
            primary = m.group(2).split(",")[0].strip()
            if primary.startswith("U+"):
                # "[U+4E00, 10]" — a reference to the IMPLICIT primary of a Han character (Kangxi radicals, circled
                # ideographs …): its group is HAN, whose marker is [81 02 02]; any tuple just above it lands there.
                pbytes = (0x81, 0x03)
            else:
                pbytes = tuple(int(b, 16) for b in primary.split()) if primary else ()
            if len(cps) == 2 and cps[0] == "FDD1":
                comment = raw.split("#", 1)[1].strip() if "#" in raw else ""
                markers.append((pbytes, comment.split(" first primary")[0].strip()))
                continue
            if len(cps) == 1 and cps[0] not in ("FDD0", "FDD1"):
                firsts[int(cps[0], 16)] = pbytes
    if not markers:
        raise SystemExit(f"{path}: no FDD1 group markers found")
    return markers, firsts


SPECIAL_GROUPS = {"SPACE": "space", "PUNCTUATION": "punct", "SYMBOL": "symbol", "CURRENCY": "currency", "DIGIT": "digit"}
# Groups whose members carry IMPLICIT weights (UTS #10 Table 16) and therefore never appear as explicit mappings:
# their primary ranges are the Table 16 bases (AAAA), in the same UCA scale as every explicit primary.
IMPLICIT_GROUPS = {"TANGUT": ("Tang", 0xFB00, 0xFB01), "NUSHU": ("Nshu", 0xFB02, 0xFB02),
                   "KHITANSMALLSCRIPT": ("Kits", 0xFB03, 0xFB03), "HAN": ("Hani", 0xFB40, 0xFBBF)}


def reorder_groups(markers, firsts, singles_first_primary, aliases):
    """The CLDR root's reordering groups in root order → [(codes: [str], first primary, last primary)] in the UCA
    (unshifted) scale. Membership of every explicit single mapping is decided by its FractionalUCA first primary
    against the FDD1 markers; markers that share a primary (Hiragana + Katakana, the two Meroitic scripts) are ONE
    group with several codes; the implicit groups take their Table 16 ranges. Verified: the groups' primary ranges
    are pairwise disjoint and in marker order (the CLDR root places every script in one contiguous primary run)."""
    import bisect
    groups = []
    for pbytes, name in markers:
        key = _norm_name(name)
        if key in SPECIAL_GROUPS:
            code = SPECIAL_GROUPS[key]
        elif key in IMPLICIT_GROUPS:
            code = IMPLICIT_GROUPS[key][0]
        elif key == "UNASSIGNED":
            continue                # the implicit tail — not a reorderable group
        elif key in aliases:
            code = aliases[key]
        else:
            raise SystemExit(f"FractionalUCA marker '{name}' is not a script PropertyValueAliases.txt knows")
        if groups and groups[-1]["pbytes"] == pbytes:
            groups[-1]["codes"].append(code)
        else:
            groups.append({"codes": [code], "pbytes": pbytes, "min": None, "max": None, "key": key})
    for g in groups:
        if g["key"] in IMPLICIT_GROUPS:
            _, lo, hi = IMPLICIT_GROUPS[g["key"]]
            g["min"], g["max"] = lo, hi
    marker_primaries = [g["pbytes"] for g in groups]
    unplaced = 0
    for cp, p in singles_first_primary.items():
        fp = firsts.get(cp)
        if fp is None:
            unplaced += 1
            continue
        i = bisect.bisect_right(marker_primaries, fp) - 1
        if i < 0:
            continue                # below the first marker (U+FFFE's minimal primary) — not in any group
        g = groups[i]
        if g["key"] in IMPLICIT_GROUPS:
            continue
        g["min"] = p if g["min"] is None else min(g["min"], p)
        g["max"] = p if g["max"] is None else max(g["max"], p)
    if unplaced > 200:
        raise SystemExit(f"{unplaced} explicit mappings have no FractionalUCA line — the two files are not the same CLDR release")
    out = []
    prev_max = -1
    for g in groups:
        if g["min"] is None:
            raise SystemExit(f"reordering group {g['codes']} has no members")
        if g["min"] <= prev_max:
            raise SystemExit(f"reordering group {g['codes']} overlaps its predecessor ({g['min']:04X} <= {prev_max:04X})")
        prev_max = g["max"]
        out.append((g["codes"], g["min"], g["max"]))
    return out


def ducet_variable_reach(groups, singles_first_primary, ducet_entries):
    """For each group, the highest primary (CLDR scale) of a member the DUCET marks variable, 0 when it marks none.
    Verified: inside a group the DUCET's variables come first, so the one primary states the set."""
    ducet = {cps[0]: next((v for p, _, _, v in ces if p), None) for cps, ces in ducet_entries if len(cps) == 1}
    reach = []
    for codes, lo, hi in groups:
        members = [(p, ducet[cp]) for cp, p in singles_first_primary.items() if lo <= p <= hi and ducet.get(cp) is not None]
        last = max((p for p, v in members if v), default=0)
        mixed = [p for p, v in members if not v and p <= last]
        if mixed:
            raise SystemExit(f"group {codes}: primary {min(mixed):04X} is not variable in the DUCET and precedes one that is ({last:04X})")
        reach.append(last)
    return reach


def cldr_groups(pool, singles, ducet_entries, p_frac, p_pva):
    """The CLDR root's reordering groups and, for each, how far the DUCET's variable marking reaches."""
    markers, fractional_firsts = parse_fractional_uca(p_frac)
    aliases = parse_property_value_aliases(p_pva)
    singles_first_primary = {}
    for cp, (off, n) in singles.items():
        p0 = pool[off][0]
        if p0:
            singles_first_primary[cp] = p0
    groups = reorder_groups(markers, fractional_firsts, singles_first_primary, aliases)
    # The CLDR `*` (variable) set must be exactly the space + punct groups — that is what maxVariable=punct means.
    space_punct = [g for g in groups if g[0][0] in ("space", "punct")]
    if len(space_punct) != 2:
        raise SystemExit("space/punct groups missing")
    var_lo, var_hi = space_punct[0][1], space_punct[1][2]
    for cp, (off, n) in singles.items():
        p0, s0, t0, v0 = pool[off]
        if p0 and (v0 != (var_lo <= p0 <= var_hi)):
            raise SystemExit(f"U+{cp:04X}: variable flag {v0} disagrees with the space/punct group range")

    return groups, ducet_variable_reach(groups, singles_first_primary, ducet_entries)


def build(table: Table, data: str, out: str) -> None:
    def path(name):
        p = os.path.join(data, table.directory, name)
        if not os.path.exists(p):
            raise SystemExit(f"missing input {p} — see data/unicode/SOURCES.md for the pinned URLs")
        return p

    p_ducet, p_ud, p_blocks = path("allkeys.txt"), path("UnicodeData.txt"), path("Blocks.txt")
    p_props = None if table.named_ideographs else path("PropList.txt")
    inputs = [p for p in (p_ducet, p_ud, p_props, p_blocks) if p]
    version, entries, siniform = parse_allkeys(p_ducet)
    ducet_entries = entries
    if table.cldr:
        p_cldr, p_frac, p_pva = path("allkeys_CLDR.txt"), path("FractionalUCA.txt"), path("PropertyValueAliases.txt")
        inputs = [p_cldr, *inputs, p_frac, p_pva]
        cldr_version, entries, _ = parse_allkeys(p_cldr)
        if cldr_version != version:
            raise SystemExit(f"UCA version skew: allkeys_CLDR.txt is {cldr_version}, allkeys.txt is {version}")
    elif table.name != "ducet-" + version:
        raise SystemExit(f"{p_ducet} is the DUCET of UCA {version}, which is not table {table.name}'s")
    ccc, digits, assigned, nfd = parse_unicode_data(p_ud, table.corrected)
    digit_runs = decimal_digit_runs(digits) if table.cldr else []
    blocks = parse_ranges_file(p_blocks)
    unified = parse_ranges_file(p_props, "Unified_Ideograph") if p_props else parse_named_ideographs(p_ud)
    ranges = implicit_ranges(blocks, unified, assigned, siniform)
    entries = entries + rearranged_pairs(entries, table.rearranged, blocks)
    refuse_open_table(table.name, entries, nfd, ccc, ranges)

    # ---- element pool (deduplicated by sequence) -------------------------------------------------------------
    pool: list[tuple[int, int, int, bool]] = []
    seq_index: dict[tuple, int] = {}

    def intern(ces):
        if ces in seq_index:
            return seq_index[ces]
        off = len(pool)
        pool.extend(ces)
        seq_index[ces] = off
        return off

    singles: dict[int, tuple[int, int]] = {}
    contractions: list[tuple[tuple[int, ...], int, int]] = []
    max_p = max_s = max_t = max_len = 0
    variable_count = 0
    for cps, ces in entries:
        for p, s, t, v in ces:
            if p > 0xFFFF or s > 0xFFFF or t > 0xFF:
                raise SystemExit(f"weight out of storage range for {cps}: {ces}")
            max_p, max_s, max_t = max(max_p, p), max(max_s, s), max(max_t, t)
            variable_count += v
        max_len = max(max_len, len(ces))
        off = intern(ces)
        if len(cps) == 1:
            if cps[0] in singles:
                raise SystemExit(f"duplicate mapping for U+{cps[0]:04X}")
            singles[cps[0]] = (off, len(ces))
        else:
            contractions.append((cps, off, len(ces)))
    if max_len > 255:
        raise SystemExit("element count per mapping exceeds one byte")

    # Every contraction's first code point must ALSO have a single mapping (or the runtime's longest-match walk
    # would have to fall back to the implicit rule mid-contraction). UCA guarantees it; verify rather than assume.
    for cps, _, _ in contractions:
        if cps[0] not in singles:
            raise SystemExit(f"contraction {['U+%04X' % c for c in cps]} whose first code point has no single mapping")

    groups, ducet_reach = cldr_groups(pool, singles, ducet_entries, p_frac, p_pva) if table.cldr else ([], [])

    # ---- serialize --------------------------------------------------------------------------------------------
    source_tag = f"{'CLDR allkeys_CLDR.txt' if table.cldr else 'DUCET allkeys.txt'} (UCA {version}) + UCD {version}"
    body = bytearray()
    body += struct.pack("<HB", FORMAT_VERSION, PRIMARY_SHIFT)
    for s in (version, source_tag):
        b = s.encode("utf-8")
        body += struct.pack("<B", len(b)) + b
    body += struct.pack("<I", len(pool))
    for p, s, t, v in pool:
        flags = (1 if v else 0) | (2 if t in UPPER_TERTIARIES else 0)
        body += struct.pack("<HHBB", p, s, t, flags)
    body += struct.pack("<I", len(singles))
    for cp in sorted(singles):
        off, n = singles[cp]
        body += struct.pack("<IIB", cp, off, n)
    body += struct.pack("<I", len(contractions))
    for cps, off, n in sorted(contractions):
        body += struct.pack("<B", len(cps))
        for cp in cps:
            body += struct.pack("<I", cp)
        body += struct.pack("<IB", off, n)
    body += struct.pack("<I", len(ccc))
    for cp in sorted(ccc):
        body += struct.pack("<IB", cp, ccc[cp])
    body += struct.pack("<H", len(ranges))
    for lo, hi, base, sub, kind in ranges:
        body += struct.pack("<IIHIB", lo, hi, base, sub, kind)
    body += struct.pack("<I", len(nfd))
    for cp in sorted(nfd):
        seq = nfd[cp]
        if len(seq) > 255:
            raise SystemExit("decomposition longer than one byte")
        body += struct.pack("<IB", cp, len(seq))
        for d in seq:
            body += struct.pack("<I", d)
    body += struct.pack("<H", len(groups))
    for (codes, lo, hi), ducet_last in zip(groups, ducet_reach):
        b = " ".join(codes).encode("ascii")
        body += struct.pack("<B", len(b)) + b + struct.pack("<HHH", lo, hi, ducet_last)
    body += struct.pack("<H", len(digit_runs))
    for cp in digit_runs:
        body += struct.pack("<I", cp)

    compressor = zlib.compressobj(9, zlib.DEFLATED, -15)      # raw deflate — what .NET's DeflateStream reads
    payload = compressor.compress(bytes(body)) + compressor.flush()
    blob = MAGIC + struct.pack("<I", len(body)) + payload

    os.makedirs(out, exist_ok=True)
    out_bin = os.path.join(out, table.name + ".bin")
    with open(out_bin, "wb") as f:
        f.write(blob)

    stats = OrderedDict(
        entries=len(entries), singleMappings=len(singles), contractions=len(contractions),
        maxContractionLength=max(len(c[0]) for c in contractions) if contractions else 1,
        elementPool=len(pool), maxElementsPerMapping=max_len, variableElements=variable_count,
        maxPrimary=f"0x{max_p:04X}", maxSecondary=f"0x{max_s:04X}", maxTertiary=f"0x{max_t:02X}",
        nonStarters=len(ccc), implicitRanges=len(ranges), reorderGroups=len(groups),
        upperElements=sum(1 for _, _, t, _ in pool if t in UPPER_TERTIARIES),
        decimalDigitRuns=len(digit_runs), canonicalDecompositions=len(nfd), maxDecompositionLength=max(len(v) for v in nfd.values()),
        rawBytes=len(body), compressedBytes=len(blob),
    )
    manifest = OrderedDict(
        format=FORMAT_VERSION, primaryShift=PRIMARY_SHIFT, ucaVersion=version, sourceTag=source_tag,
        generator="scripts/collation/generate-collation-table.py",
        inputs=OrderedDict((os.path.relpath(p, data).replace(os.sep, "/"), sha256(p)) for p in inputs),
        outputSha256=hashlib.sha256(blob).hexdigest(),
        stats=stats,
        implicitRanges=[OrderedDict(first=f"U+{lo:04X}", last=f"U+{hi:04X}", base=f"0x{base:04X}",
                                    subtract=f"0x{sub:04X}", kind=("siniform", "han-core", "han-other")[kind])
                        for lo, hi, base, sub, kind in ranges],
        reorderGroups=[OrderedDict([("codes", " ".join(codes)), ("firstPrimary", f"0x{lo:04X}"), ("lastPrimary", f"0x{hi:04X}")]
                                   + ([("lastDucetVariable", f"0x{ducet_last:04X}")] if ducet_last else []))
                       for (codes, lo, hi), ducet_last in zip(groups, ducet_reach)],
    )
    with open(os.path.join(out, table.name + ".manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifest, f, indent=2)
        f.write("\n")

    print(f"wrote {out_bin}: UCA {version}, {len(singles)} single mappings, {len(contractions)} contractions, "
          f"{len(pool)} pooled elements, {len(ccc)} non-starters, {len(ranges)} implicit ranges, "
          f"{len(nfd)} canonical decompositions, {len(groups)} reordering groups, {len(digit_runs)} decimal digit runs, {len(body)} raw / {len(blob)} compressed bytes")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--data", default="data/unicode")
    ap.add_argument("--out", default="src/WiseOwl.Cobol.Runtime/Collation/Data")
    args = ap.parse_args()
    for table in TABLES:
        build(table, args.data, args.out)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
