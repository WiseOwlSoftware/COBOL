#!/usr/bin/env python3
"""THE PAIRS OF AN EDGE BETWEEN TWO HELD EDITIONS THE LINEAGE DOES NOT LINK (2002 and 2014): which rules of the newer edition
continue a rule of the older one unchanged, so that a cleared test of the older rule credits the newer one
(DESIGN-conformance-suite.md section 3.5, kb/Work PB9150).

    python scripts/selftests/spec/lineage_edge/test_edge.py   # its cases (the case layout)
    python scripts/spec/lineage_edge.py --write [EDGE]        # docs/rearchitecture/spec-lineage-edge-<older>-<newer>.json
    python scripts/spec/lineage_edge.py --check [EDGE]        # a stale file, or a read or a table that does not fit: RED
    python scripts/spec/lineage_edge.py --side-by-side FILE [--rules FILE]
                                                              # the reads still owed, the texts of both editions beside each other

No sentence of the 1985 text is a sentence of the 2002 text, so every rule of the edge 85|2002 is paired by a change record or a
READ. The 2002 and 2014 texts print most rules in the same words, so this edge has a third way, for words that are the same on
both sides and refer to nothing that differs. It is the lineage screen's (`lineage_screen.py`): the pair is computed, the screen
asks every question its triggers know, and a pair a trigger flags is decided by a read like any other.

  THE PAIR      the rules of one kind and one construct whose words are the same once clause numbers are set aside (`key`:
                `lineage.pairing_text`, each clause number read as `#`).
  THE SCREEN    the edge's trigger table (`scripts/spec/data/lineage-screen-triggers-<older>-<newer>.json`), read by the mechanisms
                of `lineage_screen.py` and this module's own (`MECHANISMS`), which look at what the words refer to: a clause or a
                rule cited by number, an operand or a format of the general format, a defined term, an exception condition, a
                rule the edge's register names as a variant (each behaviour the compiler switches between the editions is one:
                `behaviour_errors`).
  THE READ      a pair a trigger flags, and a newer rule with no pair, is OWED a read, a case of
                `tests/version-matrix/lineage-reads-<newer>/<slice>.json` in the form of every read record (`lineage_reads.py`) that
                names the older rule in `counterpart-<older>`. A SAME its refuter UPHELD continues that rule; any other read, or
                none, continues nothing.

What this decides is the suite's TEST CREDIT alone (`obligations.continuation`): no change record is written and no inventory
verdict rests on it, as for the reads of the edge 85|2002 (kb/Work PB7218). `lineage.edge_continued_by` reads the committed file.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import re
import sys
from typing import Any, Callable, Iterable, Mapping

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
import citation  # noqa: E402
import inventory_schema  # noqa: E402
import lineage  # noqa: E402
import lineage_screen as screen  # noqa: E402  (the mechanisms and the texts)
import variants  # noqa: E402  (the edge's register)
from lineage_screen import Marks, Screen, construct_clause  # noqa: E402

REPO = inventory_schema.REPO
#: A clause number inside a rule's text: what a renumbering changes and nothing else.
CLAUSE = re.compile(r"\b(?:[1-9]\d?|[A-H])(?:\.\d+)+\b")

#: The heading a page of the source PDF leaves in a transcription.
PAGE = re.compile(r"^## Page \d+\s*$", re.M)

Rule = dict[str, Any]


def edges(schema: inventory_schema.Schema | None = None) -> tuple[str, ...]:
    """The edges whose pairs are computed here: those of the schema's `variants.edges` that name a `pairs` file."""
    return tuple(e for e, spec in (schema or inventory_schema.load_schema()).variants["edges"].items() if "pairs" in spec)


def years(edge: str) -> tuple[int, int]:
    """The two years of an edge as a band spells them (`2002|2014`)."""
    older, _, newer = edge.partition("|")
    by = {e.spelling: e.year for e in inventory_schema.load_schema().all_editions}
    return by[older], by[newer]


def table_path(edge: str) -> pathlib.Path:
    return REPO / "scripts" / "spec" / "data" / f"lineage-screen-triggers-{edge.replace('|', '-')}.json"


# -- the pairs ------------------------------------------------------------------------------------------------------------

def key(rule: Rule) -> tuple[str, str]:
    """What makes two rules the same words: the kind, and the text with its typography erased and each clause number set aside."""
    return rule["kind"], CLAUSE.sub("#", lineage.pairing_text(rule["text"]))


#: The titles of the blocks every construct's clause has: such a clause is named by its construct, the rule's `subject`.
BLOCKS = frozenset({"general format", "general formats", "syntax rules", "general rules", "arguments", "argument", "returned values",
                    "returned value", "general"})


def construct_name(rule: Rule, titles: Mapping[str, str] | None = None) -> str:
    """The construct a rule belongs to, by name: the title of its own clause (`titles`: clause number to title), or its `subject` where
    that clause is a block of the construct's. The sentence `The type of this function is numeric` stands in every function's
    clause under one subject; the clause's title is what tells the functions apart."""
    title = (titles or {}).get(rule["section"], "").strip()
    return title if title and title.lower() not in BLOCKS else rule["subject"]


def _words(name: str) -> list[str]:
    return re.sub(r"\b(rule|format|value|argument)s\b", r"\1", name.strip().lower()).split()


def same_construct(a: str, b: str) -> bool:
    """One construct, as the two editions name it: the same words, or one name's words extending the other's (`LOCALE-DATE` and
    `LOCALE-DATE function`)."""
    x, y = _words(a), _words(b)
    n = min(len(x), len(y))
    return n > 0 and (x[:n] == y[:n] or x[-n:] == y[-n:])


def pairs(older: Iterable[Rule], newer: Iterable[Rule], titles_older: Mapping[str, str] | None = None,
          titles_newer: Mapping[str, str] | None = None) -> list[dict[str, Any]]:
    """The pairs as the screen reads them, one per older rule: `rule-id` the older rule, `to` the newer rules of its words, `match`
    `exact`, or `other-subject` when no newer rule of the words is of its construct. A newer rule that several older rules share (one
    construct prints a sentence twice) goes to the one of its own ordinal and format band; where none decides, every one of them is
    marked `shared`. A rule of another construct is a target only of an older rule its own construct does not continue: the sentence
    a new function's clause repeats is a rule of the new function."""
    by: dict[tuple[str, str], list[Rule]] = {}
    for r in older:
        by.setdefault(key(r), []).append(r)
    own: dict[str, list[str]] = {}
    match: dict[str, str] = {}
    elsewhere: dict[str, list[str]] = {}
    for r in newer:
        hits = by.get(key(r), [])
        name = construct_name(r, titles_newer)
        mine = [h for h in hits if same_construct(construct_name(h, titles_older), name)]
        if not mine:
            for h in hits:
                elsewhere.setdefault(h["id"], []).append(r["id"])
            continue
        same_place = [h for h in mine if h["ordinal"] == r["ordinal"] and h.get("band-formats") == r.get("band-formats")]
        found = same_place if len(mine) > 1 and len(same_place) == 1 else mine
        for h in found:
            own.setdefault(h["id"], []).append(r["id"])
            match[h["id"]] = "shared" if len(found) > 1 or match.get(h["id"]) == "shared" else "exact"
    return [{"rule-id": rid, "to": to, "match": match[rid]} for rid, to in own.items()] + [
        {"rule-id": rid, "to": to, "match": "other-subject"} for rid, to in elsewhere.items() if rid not in own]


# -- the mechanisms of an edge: what the same words refer to. Each returns {older rule-id: detail}. ------------------------

def _pairs_of(s: Screen) -> Iterable[tuple[Rule, Rule]]:
    """Each pair of one newer rule, `(older, newer)`: a pair of several is flagged by `pair-targets`, whatever it refers to."""
    for x in s.pairs:
        if len(x["to"]) == 1:
            yield s.rules[x["rule-id"]], s.newer_rules[x["to"][0]]


def _clause_words(s: Screen, year: int, clause: str) -> list[str] | None:
    """The words of a clause of `year` with its subclauses, None when the text has no such clause. The transcription's page headings
    (`## Page 200`) are no words of it."""
    texts = s.clauses(year)
    return s.once(f"words {year} {clause}", lambda: screen.diff_words(PAGE.sub("", texts.subtree(clause)))) if clause in texts.own else None


#: What stands between the two clause numbers of a range: `9.1.12.1 through 9.1.12.9`, `8.4.5.1, Local and global names, through 8.4.5.10`.
_THROUGH = re.compile(r"(?:, [A-Z][^.;,]*,?)? (?:through|thru|to) ")


def cited_clauses(text: str, order: Iterable[str]) -> list[str]:
    """The clauses a rule cites, in the order of its words. A range stands for every clause of `order` (the text's own clauses) between
    its two ends, on their level: a subclause belongs to the clause above it."""
    found = list(CLAUSE.finditer(text))
    out: list[str] = []
    for i, m in enumerate(found):
        out.append(m[0])
        if i + 1 < len(found) and _THROUGH.fullmatch(text[m.end():found[i + 1].start()]):
            (above, _, first), (beside, _, last) = m[0].rpartition("."), found[i + 1][0].rpartition(".")
            if above == beside:
                held = [c for c in order if c.rpartition(".")[0] == above]
                out += [c for c in held if int(first) < int(c.rpartition(".")[2]) < int(last)]
    return out


def _cited_clause(s: Screen, p: dict[str, Any]) -> Marks:
    """A clause the two texts cite in one place is not the same words on the two sides, its subclauses included; a range cites every
    clause inside it, and a range that holds another number of clauses differs."""
    out = {}
    for old, new in _pairs_of(s):
        why = set()
        cited = cited_clauses(old["text"], s.clauses(s.year).own), cited_clauses(new["text"], s.clauses(s.newer_year).own)
        if len(cited[0]) != len(cited[1]):
            why.add("a range of clauses holds another number of them")
        for a, b in zip(*cited):
            x, y = _clause_words(s, s.year, a), _clause_words(s, s.newer_year, b)
            if x is None or y is None or x != y:
                why.add(f"§{s.year}:{a} against §{s.newer_year}:{b}")
        if why:
            out[old["id"]] = "; ".join(sorted(why))
    return out


_RULE_REF = re.compile(r"\b(?:(syntax|general|argument|returned[ -]values?) )?rules? (\d+)((?:[a-z]\b)?(?:(?:,| and| or| through|, and| to)+ \d+[a-z]?)*)",
                       re.I)
_REF_KIND = {"syntax": "SR", "general": "GR", "argument": "AR"}


def _numbered(rules: dict[str, Rule]) -> dict[tuple[str, str, int], list[Rule]]:
    out: dict[tuple[str, str, int], list[Rule]] = {}
    for r in rules.values():
        out.setdefault((construct_clause(r), r["kind"], r["ordinal"]), []).append(r)
    return out


def _cited_rule(s: Screen, p: dict[str, Any]) -> Marks:
    """The rule cites a rule of its own construct by number, and the two rules of that number are not one pair."""
    older, newer = s.once("numbered older", lambda: _numbered(s.rules)), s.once("numbered newer", lambda: _numbered(s.newer_rules))
    to = s.once("pair targets", lambda: {x["rule-id"]: set(x["to"]) for x in s.pairs})
    out = {}
    for old, new in _pairs_of(s):
        bad = set()
        for m in _RULE_REF.finditer(old["text"]):
            kind = _REF_KIND.get(m[1].lower(), "RV") if m[1] else old["kind"]
            for n in {int(m[2]), *(int(d) for d in re.findall(r"\d+", m[3]))}:
                a, b = older.get((construct_clause(old), kind, n), []), newer.get((construct_clause(new), kind, n), [])
                if not a or not b or not all(any(y["id"] in to.get(x["id"], ()) for y in b) for x in a):
                    bad.add(f"{kind}{n}")
        if bad:
            out[old["id"]] = "rules cited by number that are not the same words on the two sides: " + ", ".join(sorted(bad))
    return out


_OPERAND = re.compile(r"\b[a-z]+(?:-[a-z]+)*-\d+\b")
_FORMAT_NAME = re.compile(r"\bformats? \d", re.I)
_FORMAT_HEAD = re.compile(r"\bFormat (\d+)\s*\(([^)]*)\)")
_TOKEN = re.compile(r"[A-Za-z][A-Za-z0-9-]*")


def operand_places(formats: Iterable[str]) -> dict[str, frozenset[str]]:
    """Each operand of a general format to the places it stands in, each the nearest keyword before it: an operand behind the same
    keywords is the same operand, whatever phrase the newer edition added elsewhere in the format."""
    out: dict[str, set[str]] = {}
    for text in formats:
        before = ""
        for w in _TOKEN.findall(re.sub(r"<[^>]+>", "", text)):
            if w.isupper():
                before = w
            elif _OPERAND.fullmatch(w):
                out.setdefault(w, set()).add(before)
    return {k: frozenset(v) for k, v in out.items()}


def _formats(rules: dict[str, Rule]) -> dict[str, list[str]]:
    out: dict[str, list[str]] = {}
    for r in rules.values():
        if r["kind"] == "FMT":
            out.setdefault(construct_clause(r), []).append(r["text"])
    return out


def _format_operand(s: Screen, p: dict[str, Any]) -> Marks:
    """The rule names an operand of its general format that stands behind other keywords in the other edition's format, or a format by
    its number (in its text, or by the band it stands in) and the two editions number the formats otherwise."""
    older, newer = s.once("formats older", lambda: _formats(s.rules)), s.once("formats newer", lambda: _formats(s.newer_rules))
    out = {}
    for old, new in _pairs_of(s):
        a, b = older.get(construct_clause(old), []), newer.get(construct_clause(new), [])
        if old["kind"] == "FMT" or [key({"kind": "", "text": t}) for t in a] == [key({"kind": "", "text": t}) for t in b]:
            continue
        x, y = operand_places(a), operand_places(b)
        why = sorted({o for o in _OPERAND.findall(old["text"]) if x.get(o) != y.get(o)})
        if _FORMAT_NAME.search(old["text"]) or old.get("band-formats"):
            heads = [[(n, t.strip().lower()) for f in side for n, t in _FORMAT_HEAD.findall(f)] for side in (a, b)]
            if heads[0] != heads[1]:
                why.append("the numbers of its formats")
        if why:
            out[old["id"]] = ", ".join(why)
    return out


_EXCEPTION = re.compile(r"\bEC(?:-[A-Z0-9]+)+\b")


def exception_rows(text: str) -> dict[str, frozenset[str]]:
    """Each exception condition to its rows of the table of exception conditions (`| EC-SIZE-ZERO-DIVIDE | Fatal | ... |`)."""
    out: dict[str, set[str]] = {}
    for ln in text.splitlines():
        cells = [c.strip() for c in ln.strip().strip("|").split("|")]
        if ln.lstrip().startswith("|") and len(cells) == 3 and _EXCEPTION.fullmatch(cells[0]):
            out.setdefault(cells[0], set()).add(" ".join(screen.diff_words(" ".join(cells[1:]))))
    return {k: frozenset(v) for k, v in out.items()}


def _exception_condition(s: Screen, p: dict[str, Any]) -> Marks:
    """The rule names an exception condition whose row of the standard's table (its category, its meaning) differs."""
    rows = [s.once(f"exceptions {y}", lambda y=y: exception_rows("\n".join(s.clauses(y).own.values()))) for y in (s.year, s.newer_year)]
    out = {}
    for old, _new in _pairs_of(s):
        if bad := sorted({e for e in _EXCEPTION.findall(old["text"]) if rows[0].get(e) != rows[1].get(e)}):
            out[old["id"]] = ", ".join(bad)
    return out


def _register(s: Screen, p: dict[str, Any]) -> Marks:
    """The pair names a rule that a variant of the edge's register names, on either side."""
    named: dict[str, list[str]] = s.table["register"]
    out = {}
    for x in s.pairs:
        if items := sorted({i for r in (x["rule-id"], *x["to"]) for i in named.get(r, [])}):
            out[x["rule-id"]] = ", ".join(items)
    return out


_CONTAINER = r"(?P<name>(?:[A-Za-z][\w-]* ){1,4}?(?:paragraph|clause|statement|phrase|entry|directive))\b"
_OF = r"(?: \w+){0,2}? (?:in|of|for|within|under|from) (?:the|an?|any|that|this|each|every|its)"
#: The members a general format prints, named by what holds them: `the clauses in the OPTIONS paragraph`.
_MEMBERS = re.compile(rf"\b(?:clauses|phrases|options|paragraphs|(?:any|each|every|no) (?:other |optional )?(?:clause|phrase|option)){_OF} {_CONTAINER}")
#: The same members left out: `a CLOSE statement without any optional phrases`.
_WITHOUT = re.compile(rf"\b{_CONTAINER} without (?:any|either)(?: of the)?(?: optional)? (?:phrase|clause|option)s?\b")
#: The members of the rule's own construct: `the clauses that follow file-name-1`, `the remaining clauses`, `none of the phrases`.
_OWN_MEMBERS = re.compile(
    r"\b(?:(?:all|any|other|remaining|each|every|optional|permitted|both|either|none)(?: of the| of these| other| remaining| optional| permitted)*"
    r" (?:clause|phrase|option)s?\b|(?:clause|phrase|option)s that (?:follow|precede)\b)", re.I)
#: What the whole clause of another construct settles: its rules, its formats by number, what it admits as an operand.
_WHOLE = re.compile(rf"\b(?:rules?(?: \d+[a-z]?)?|formats? \d+|(?:sending |receiving )?operands?){_OF} {_CONTAINER}", re.I)

#: The same whole clause, deferred to by validity: `a SET statement shall be valid`, `the same as for a MOVE statement`.
_DEFERS = re.compile(r"(?:the same as (?:if|for|in) (?:an?|the)|in accordance with the|(?=an? [A-Z][A-Z -]* \w+ (?:shall be|is|would be) valid)an?)"
                     r" (?:[a-z]+ ){0,3}(?P<name>(?:[A-Z][A-Z-]+ )+(?:paragraph|clause|statement|phrase|entry|directive))\b")


def _containers(s: Screen, name: str) -> list[str | None]:
    """The clause of each edition whose title is `name` (`OPTIONS paragraph`), None where the text has none. The pattern may take a word
    before the name with it (`associated file description entry`), so the longest ending of `name` that is a title is the container."""
    out: list[str | None] = []
    words = name.lower().split()
    for y in (s.year, s.newer_year):
        titles = s.once(f"titles {y}", lambda y=y: {t.lower(): c for c, t in reversed(list(s.clauses(y).title.items()))})
        out.append(next((titles[n] for i in range(len(words) - 1) if (n := " ".join(words[i:])) in titles), None))
    return out


def _named_set(s: Screen, p: dict[str, Any]) -> Marks:
    """The rule speaks of a set it does not list, and the set is not the same on the two sides. A set is named by what holds it: the
    clauses, phrases or options of a construct (the construct's general format prints them), those of the rule's own construct, the
    rules or the operands of another construct (its whole clause settles them), or by a general name (`p["sets"]`: the set, a pattern,
    and the clause of each edition that lists its members)."""
    formats = s.once("formats older", lambda: _formats(s.rules)), s.once("formats newer", lambda: _formats(s.newer_rules))

    def printed(clauses: Iterable[str | None]) -> bool:
        a, b = ([key({"kind": "", "text": t}) for t in f.get(c or "", [])] for f, c in zip(formats, clauses))
        return bool(a) and a == b

    def worded(clauses: Iterable[str | None]) -> bool:
        a, b = (_clause_words(s, y, c) if c else None for y, c in zip((s.year, s.newer_year), clauses))
        return a is not None and a == b

    out = {}
    for old, new in _pairs_of(s):
        text, why = " ".join(old["text"].split()), set()
        for pattern in (_MEMBERS, _WITHOUT):
            why |= {f"the members of the {m['name']}" for m in pattern.finditer(text) if not printed(_containers(s, m["name"]))}
        why |= {f"what the {m['name']} settles" for m in _WHOLE.finditer(text) if not worded(_containers(s, m["name"]))}
        for m in _DEFERS.finditer(text):
            deferred = _containers(s, m["name"])
            if deferred[0] != construct_clause(old) and not worded(deferred):
                why.add(f"what the {m['name']} settles")
        if old["kind"] != "FMT" and _OWN_MEMBERS.search(text) and not printed((construct_clause(old), construct_clause(new))):
            why.add("the members of its own general format")
        why |= {name for name, pattern, a, b in p.get("sets", []) if re.search(pattern, text, re.I) and not worded((a, b))}
        if why:
            out[old["id"]] = "; ".join(sorted(why))
    return out


MECHANISMS: dict[str, Callable[[Screen, dict[str, Any]], Marks]] = {
    "named-set": _named_set, "cited-clause": _cited_clause, "cited-rule": _cited_rule, "format-operand": _format_operand,
    "exception-condition": _exception_condition, "register": _register}
screen.MECHANISMS.update(MECHANISMS)


def register_rows(register: variants.Register) -> dict[str, list[str]]:
    """Each rule of either side that a variant names to the ids of the variants."""
    out: dict[str, list[str]] = {}
    for item in register.variants():
        for rule in (*item.rows_older, *item.rows_newer):
            out.setdefault(rule, []).append(item.id)
    return out


def screen_of(edge: str, table: dict[str, Any] | None = None) -> Screen:
    """The screen of `edge`: its older edition's rules, its newer edition's, the pairs and its trigger table."""
    older, newer = years(edge)
    schema = inventory_schema.load_schema()
    if table is None:
        table = json.loads(table_path(edge).read_text(encoding="utf-8"))
        screen.triggers(table)
        register = variants.load(edge, schema)
        table["register"] = register_rows(register)
        table["register-sources"] = {x: i.verdict for i in register.items for x in i.sources}
    s = Screen.between(older, newer, [], table)
    s.pairs = pairs(s.rules.values(), s.newer_rules.values(), s.clauses(older).title, s.clauses(newer).title)
    return s


# -- what each newer rule is ----------------------------------------------------------------------------------------------

def read_from(edge: str) -> dict[str, str]:
    """What the pairs of `edge` are computed from, each with the digest `lineage.edge_continued_by` holds the file to: both editions'
    texts and catalogs, the trigger table and the register."""
    schema = inventory_schema.load_schema()
    held = [inventory_schema.edition(y) for y in years(edge)]
    texts = [citation.transcription(e.year) or REPO / f"(no transcription of {e.year})" for e in held]
    paths = [*texts, *(REPO / e.catalog for e in held), table_path(edge), variants.register_path(schema, edge)]
    return {p.relative_to(REPO).as_posix(): lineage.content_digest(p) for p in paths}


def document(edge: str, s: Screen, sources: Mapping[str, str]) -> dict[str, Any]:
    """The committed file of `edge`: `continued`, each newer rule to the one older rule whose words it has and which no trigger flags;
    `owed`, each other newer rule with the older rules of its words (none for a rule reworded, added or moved to another construct) and
    what a read must answer. `sources` is what it was computed from (`read_from`)."""
    marks = screen.text_marks(s)
    by_newer: dict[str, list[str]] = {}
    for x in s.pairs:
        for t in x["to"]:
            by_newer.setdefault(t, []).append(x["rule-id"])
    flags = {old: {name: m[old] for name, m in marks.items() if old in m} for old in s.rules}
    continued, owed = {}, {}
    for rid in s.newer_rules:
        olds = by_newer.get(rid, [])
        if len(olds) == 1 and not flags[olds[0]]:
            continued[rid] = olds[0]
        else:
            owed[rid] = {f"counterpart-{s.year}": olds, "flags": flags[olds[0]] if len(olds) == 1 else {}}
    older, newer = edge.split("|")
    counts = {"rules": len(s.newer_rules), "continued": len(continued), "owed": len(owed),
              "owed, no older rule of the same words": sum(1 for o in owed.values() if not o[f"counterpart-{s.year}"]),
              **{f"flagged {name}": len(m) for name, m in marks.items()}}
    return {"_comment": [
        f"THE PAIRS OF THE EDGE {edge} (lineage_edge.py, kb/Work PB9150; DESIGN-conformance-suite.md section 3.5). `continued`: each",
        f"{newer} rule whose words are one {older} rule's and refer to nothing that differs; `owed`: every other {newer} rule, with the",
        f"{older} rules of its words and the flags a read must answer (tests/version-matrix/lineage-reads-{newer}/). It serves the",
        "suite's test credit alone (lineage.edge_continued_by): no change record and no inventory verdict rests on it.",
        "Regenerate: python scripts/spec/lineage_edge.py --write; --check fails when it is stale."],
        "edge": edge, "read-from": dict(sources), "counts": counts, "continued": continued, "owed": owed}


def pairs_path(edge: str, schema: inventory_schema.Schema | None = None) -> pathlib.Path:
    return REPO / (schema or inventory_schema.load_schema()).variants["edges"][edge]["pairs"]


def behaviour_errors(s: Screen) -> list[str]:
    """The dialect behaviours that changed on the edge which no variant of its register states: the `register` trigger flags the rules
    a variant names, so a behaviour stands for its rules only through the variant judged from its `source`."""
    placed, judged = s.table.get("behaviours", {}), s.table.get("register-sources", {})
    out = []
    for b in screen.behaviour_window(s):
        source = placed.get(b["id"], {}).get("source")
        if judged.get(source) != "variant":
            out.append(f"behaviours.{b['id']}: its source {source!r} is no source of a variant of the edge's register")
    return out


def read_errors(edge: str, s: Screen) -> list[str]:
    """Why a read record of the edge does not fit: a counterpart the older catalog lacks, a SAME with none, or a SAME of a pair the
    screen flags that leaves a flag of it unanswered (a flag is a question the read must answer, by the trigger's name)."""
    import lineage_reads  # noqa: PLC0415  (the one normalization of a read record; this module's cases need none)
    flags = {old: m for old, m in ((x["rule-id"], x) for x in s.pairs)}
    marks = screen.text_marks(s)
    out = []
    directory = lineage_reads.reads_dir(s.newer_year)
    lineage_reads.load(s.newer_year)   # the digests and the shape of every record (a SystemExit names what cannot be read)
    for path in sorted(directory.glob("*.json")) if directory.is_dir() else []:
        for c in json.loads(path.read_text(encoding="utf-8"))["read"]["cases"]:
            named = c.get(f"counterpart-{s.year}") or []
            where = f"{path.stem}: {c['rule-id']}"
            out += [f"{where} names {r}, which the {s.year} catalog does not hold" for r in named if r not in s.rules]
            if c["verdict"] != "SAME":
                continue
            if not named:
                out.append(f"{where} is SAME and names no {s.year} rule in counterpart-{s.year}")
            answered = " ".join((c.get("flags-answered") or {}))
            for old in named:
                if old in flags and c["rule-id"] in flags[old]["to"]:
                    out += [f"{where}: the flag {name} ({m[old]}) is unanswered" for name, m in marks.items()
                            if old in m and name not in answered]
    return out


# -- the command line -----------------------------------------------------------------------------------------------------

def side_by_side(edge: str, s: Screen, doc: dict[str, Any], rules: Iterable[str] | None = None) -> str:
    """The reads still owed, each newer rule beside the older rule it is read against: its counterpart of the same words, or the older
    rule of its kind nearest in words (a place to start, never a pair)."""
    import difflib  # noqa: PLC0415
    held = lineage.upheld_reads(s.newer_year, s.year)

    def name(r: Rule, year: int) -> str:
        return construct_name(r, s.clauses(year).title)

    by_kind: dict[str, list[tuple[list[str], Rule]]] = {}
    for r in s.rules.values():
        by_kind.setdefault(r["kind"], []).append((screen.diff_words(r["text"]), r))
    out = []
    for rid in rules if rules is not None else doc["owed"]:
        if rid not in doc["owed"] or rid in held:
            continue
        entry, new = doc["owed"][rid], s.newer_rules[rid]
        olds = [s.rules[o] for o in entry[f"counterpart-{s.year}"]]
        if not olds:
            words = screen.diff_words(new["text"])
            near = [(difflib.SequenceMatcher(None, words, w, autojunk=False).ratio(), r["id"], r)
                    for w, r in by_kind.get(new["kind"], []) if same_construct(name(r, s.year), name(new, s.newer_year))]
            olds = [max(near)[2]] if near else []
        out.append(f"## {rid} ({new['subject']})\n{edge.split('|')[1]}: {new['text']}")
        out += [f"{edge.split('|')[0]} {o['id']}: {'(the same words)' if key(o) == key(new) else o['text']}" for o in olds] or ["(no older rule of the construct)"]
        out += [f"  flag {name}: {detail}" for name, detail in entry["flags"].items()]
        out.append("")
    return "\n".join(out)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="The pairs of an edge between two held editions the lineage does not link (kb/Work PB9150).")
    ap.add_argument("--write", action="store_true", help="write the edge's file")
    ap.add_argument("--check", action="store_true", help="the file is current, the table and the reads fit (a gate audit)")
    ap.add_argument("--side-by-side", metavar="FILE", help="write the reads still owed, both texts beside each other")
    ap.add_argument("--rules", metavar="FILE", help="with --side-by-side: a JSON list of the newer rule ids to write")
    ap.add_argument("--edge", help="one edge (default: every edge with pairs)")
    a = ap.parse_args(argv)
    if not (a.write or a.check or a.side_by_side):
        ap.print_help()
        return 2
    red = []
    for edge in [a.edge] if a.edge else edges():
        s = screen_of(edge)
        doc = document(edge, s, read_from(edge))
        path = pairs_path(edge)
        print(f"{edge}: " + ", ".join(f"{k} {v}" for k, v in doc["counts"].items()))
        if a.side_by_side:
            wanted = json.loads(pathlib.Path(a.rules).read_text(encoding="utf-8")) if a.rules else None
            pathlib.Path(a.side_by_side).write_text(side_by_side(edge, s, doc, wanted), encoding="utf-8", newline="\n")
            continue
        text = json.dumps(doc, indent=1, ensure_ascii=False) + "\n"
        errs = screen.table_errors(s) + behaviour_errors(s) + read_errors(edge, s)
        for o in screen.undecided(s):
            print(f"  · owed: {o}")
        for e in errs:
            print(f"  ⛔ {e}")
        if a.write:
            path.write_text(text, encoding="utf-8", newline="\n")
            print(f"wrote {path.relative_to(REPO)}")
        elif not path.exists() or path.read_text(encoding="utf-8") != text:
            print(f"⛔ STALE: {path.relative_to(REPO)}")
            errs.append("stale")
        if errs:
            red.append(edge)
    if a.check:
        print(f"=== LINEAGE EDGE: {'GREEN' if not red else f'RED ({red}; lineage_edge.py --write regenerates the file)'} ===")
    return 1 if red else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
