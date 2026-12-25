#!/usr/bin/env python3
"""Find INHERITED citations in the docs — a quoted fragment that is real, but filed under the wrong clause.

    python scripts/spec/audit_doc_citations.py              # report (misfiled citations only)
    python scripts/spec/audit_doc_citations.py --check      # exit 1 on any finding (the gate)
    python scripts/spec/audit_doc_citations.py --all        # also list quotes found nowhere (noisy; see below)
    python scripts/spec/audit_doc_citations.py --self-test  # prove the check FAILS on a known defect

⛔ WHAT THIS LOOKS FOR, AND WHY IT IS NARROW ON PURPOSE. CLAUDE.md rule 1: "The failure mode is not inventing a
citation, it is INHERITING one — a queue entry or design doc carries a §, its quoted text is genuinely in the
standard, and the clause NUMBER is never re-derived before it propagates." That defect has an exact mechanical
signature: the quoted text IS in the spec, and it is NOT in the clause the doc names.

⛔ A CITATION IS WRITTEN IN MORE THAN ONE ORDER, AND ASSUMING ONE OF THEM IS HOW THIS AUDIT ACCUSED FOUR CORRECT
SITES. The first version anchored on the § and took the next quote on the line — i.e. it could
read `§2023:15.39.1 "depends on the type of argument-1"` and nothing else. This repository also writes:

  · the POSTFIX form, `"depends on the type of argument-1" §2023:15.39.1,` — the citation follows what it supports.
    The prefix reading blames whichever § happens to sit
    nearest BEFORE the quote, which is the PREVIOUS quote's citation, so it reports false "misfilings". Worse than the
    false positives is the blind spot behind them — a quote cited in the postfix form would never be checked against
    its clause AT ALL, so a misfiling written that way would be invisible. Reading both orders removes the false
    positives and puts the postfix citations under the check.
  · the TABLE form, `| 85-1 | "each compiler accepts …" | §1985:IV.7.1 |` — the quotation in one cell and its
    citation in the next. Paired only when the quote cell holds ONE quotation and the citation cell ONE citation, and the
    cell before the quote cites nothing (that is the prefix form's). A doc whose quoted table rows pair with nothing is
    reported UNREAD, so a shape the audit cannot read is a red and not a silence.
  · the BACK-REFERENCE form, `§2023:15.2 … "no digits to the right of the decimal point" (item 5)` — the clause is
    named earlier in the sentence and the quote points back at it by rule number. That one is NOT made
    mechanical here and is not meant to be: a citation no tool can resolve is a citation nothing checks, which
    is the state rule 1 exists to end. The repair is to write the clause number next to the quote it supports.

THE ORDER RULE, then: the citation of a quoted fragment is the clause that FOLLOWS it and closes (a bracket, a
comma, a full stop, a `/` or `·` in a citation list) if there is one, else the nearest clause BEFORE it on the
same line. A `§` that opens an aside instead of closing — `"…the NATIONAL phrase" (§2023:13.18.29 — and my first
draft cited …)` — is deliberately not read as the quote's citation: it is a pointer at a construct the quote
NAMES, and reading it as the source would accuse a note that is correct.

⚠ THE SIGNAL IS SHARP, NOT PERFECT, and the first run proved it — do not treat a hit as a defect without reading
the line. `--find` reports the first clause containing the text, and a phrase can legitimately appear in several;
a doc may also name two clauses in one sentence, or quote a defined TERM rather than spec prose. The patterns
below are calibrated against both, and every remaining hit still deserves a human glance before an edit.

⚠ THE BROAD VERSION OF THIS CHECK IS WORTHLESS, and it was written first. Matching every `§N.N … "quoted text"`
pair and demanding the text be inside that clause reported 133 failures out of 183, essentially all of them its
own fault: quotes captured across a markdown blockquote marker, paraphrases attributed to a clause, quoted LABELS
(`"shall-not-with-APPLY-COMMIT"`, `"element; para; line"`) that were never claims about spec text at all, and
`§1.6`-style references to a DOC's own sections. A doc uses quotation marks for both quoting and naming, and
nothing in the text distinguishes them — so that check cannot be made precise and is not offered as a gate.
It survives behind `--all`, clearly labelled, because the residue is worth eyeballing occasionally.

This is the same lesson the figure audits taught (`plan §0`: "MY CHECKERS WERE BUGGIER THAN THE TRANSCRIPTION" —
76 findings went to 1 as three tool bugs came out). Confirm a measured defect before changing anything.

FOUND BY THE FIRST RUN (all corrected in the same change set):
  · `DESIGN.md` cited "§2023:12.3.7 GR7 k3 … distinct ascending" TWICE — a phrase that appears NOWHERE in the (citation-audit: example)
    standard. A Phase-B agent inherited it into a fix-queue finding. The real rule is §2023:12.3.7.4 GR7 1.3.
  · `REDEFINES_DESIGN.md` cited §2023:13.18.60 for GR4/GR11 text really in §2023:13.18.60.4 — one level short,
    the CA37/CA38 shape.
  · `PHASE-11-scout-notes.md` cited §2023:13.18.62 for text really in §2023:13.18.63.4 GR4c.
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import citation_corpus  # noqa: E402
import cite as cite_mod  # noqa: E402
import citation  # noqa: E402  (the one citation format and its parser)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

REPO = citation_corpus.REPO

#: A quoted fragment that could be spec prose: lower-case opening (so a sentence-initial capital, which a doc
#: would have had to re-case, is not read as a verbatim quotation) and long enough to be prose rather than a
#: label. ⚠ A 30-character floor, not 18, and it was earned: below that a quote is usually a defined TERM
#: ("implementor-defined", "the end of the PERFORM"), and a term legitimately appears in many clauses — so
#: --find locating it elsewhere says nothing about the clause the doc named.
QUOTED = r'["“](?P<q>[a-z][^"”\n]{30,90})["”]'

#: FORM 1 — the citation PRECEDES the quote: `§2023:14.9.7.3 SR2: "this statement shall not …"`.
#: ⚠ `[^§"“\n]` between the clause and the quote — NOT `[^"“\n]`. A sentence may name two clauses before it
#: quotes ("never the §2023:13.18.38 window — §2023:14.2.3 GR8 says …"), and the citation being made is the NEAREST one.
#: The greedy form blamed the wrong clause and reported a CORRECT citation as misfiled.
#: The citation itself is `citation.PATTERN`, the one citation pattern, read back by `_cited`.
PAT = re.compile(citation.PATTERN + r'[^§"“\n]{0,80}' + QUOTED)

#: FORM 2 — the citation FOLLOWS the quote and CLOSES it off: `"depends upon the argument types" §2023:15.18.1)`.
#: Three calibrations, each of which stops this form from reading something that is not a citation:
#:  · `(?!\.\d)` — the clause number is taken WHOLE. Without it the greedy number backtracks against the
#:    `.`-in-the-terminator alternative and `§2023:12.3.7.3 SR16g / SR17d` reads as a citation of §2023:12.3.7 — a
#:    correct citation reported as one level short, which is the very defect shape this audit hunts.
#:  · a rule designator may sit between the clause and the terminator (`§2023:14.9.7.3 SR2)`, `§2023:15.2 item 5)`), and a (citation-audit: example)
#:    sub-item letter after it (`§2023:14.9.25.4 GR9 a:`): without it the quote paired with the prefix citation before it.
#:  · the citation must CLOSE — bracket, comma, stop, or the `/` and `·` of a citation list. A `§` followed by
#:    more prose is an aside about a construct the quote names, not the quote's source (see the order rule).
POST = re.compile(QUOTED + r'\s{0,2}[(\[]?(?:ISO\s+)?' + citation.PATTERN + r'(?!\.\d)'
                  r'(?:\s+(?:' + '|'.join(citation.RULE_KINDS) + r'|item|rule)\s?\d+[a-z]?\)?(?:\s[a-z](?=[:,.;]))?)?'
                  r'\s*(?:[)\],.;:/·]|$)')

#: Marks that a "quote" is elided, marked up, or otherwise not verbatim — never a checkable citation.
#: ⚠ BOTH SPELLINGS OF THE ELLIPSIS, and the ASCII one was missing until the ELIDED arm measured its absence.
#: `"minimum ... logical record size in bytes"` (`FixedFileAttributes.cs:34`) and `"the first reference ... in
#: the run unit"` (a note's title) are authors marking an elision HONESTLY — exactly what `…` means
#: here — and the new arm reported both as defects because this tuple knew only U+2026. A convention that
#: depends on which of two identical-looking characters the author typed is not a convention.
NOT_VERBATIM = ("…", "...", ">", "*", "`")

#: ⛔ AND A MISFILING THAT IS BEING REPORTED AS A MISFILING IS NOT A DEFECT. The kb/Work note for this family is
#: a table of "this file says §X, the text is really in §Y"; every row spells a wrong pairing, on purpose, and
#: no per-line disclaimer survives being tabulated — the row IS `§2023:8.6.6 | "shall not be specified …"`. A file may
#: declare itself with the marker below, which says "the § / quote pairings in here are QUOTED, not asserted".
#: It is a whole-file opt-out, it is visible in the file, and it is the same mechanism (and the same 40-line
#: window) `audit_code_citations.py` gives the note that names phantom clauses on purpose.
MARKER = "audit-doc-citations: names-misfilings"


#: ⛔ THE ELIDED-QUOTATION ARM. A quotation that `--find` locates NOWHERE lands in `absent`,
#: which is the bucket this audit deliberately does not gate on: a doc quotes LABELS and paraphrases as well
#: as spec text and nothing distinguishes them. But ONE shape inside that bucket IS decidable — a quotation
#: that is the clause's OWN SENTENCE WITH WORDS DROPPED. `EmitterState.cs:29` and `ControlFlowEmitter.cs:70`
#: carried §2023:14.9.14.4 GR5a as *"the most closely preceding, unterminated inline PERFORM"*; the standard says
#: *"the most closely preceding, and as yet unterminated, inline PERFORM"*. Right clause, right rule,
#: quotation marks around words the standard does not contain in that order — and BOTH audits reported zero
#: on it for as long as it shipped. A paraphrase cannot pass this test: its words do not appear IN ORDER
#: inside the clause. A LABEL cannot either. Only an elision can, which is what makes the arm gateable.
#: `SLACK` is what "with words dropped" is allowed to mean: the window in the standard that carries the
#: quote's words in order may be half again as long, plus three. Below `FLOOR` words a subsequence match is
#: a coincidence rather than a quotation, and that floor is what keeps an ordinary phrase out.
ELIDE_SLACK, ELIDE_FLOOR = 1.5, 5

#: ⛔ THE PAIRED REGISTERS: files whose entries hold a citation and its quotation in two fields, not in prose, and stand
#: on that quotation (`conformance-suite/implementor-only.json`: a row owes no suite test because the cited rule leaves
#: every effect of it to the implementor, DESIGN-conformance-suite.md section 6.1). Prose may quote a label, so a quote
#: found nowhere is not gated there; here every pair must hold by cite.py's own ruling of the whole citation, its rule
#: when it names one (`cite.resolve`), or an inherited clause number or a misquote stands behind a row nobody tests. A
#: paired register that is missing is itself a finding: a register moved without this list would pass unread. A register that
#: is a directory holds one file per entry: `conformance-suite/readings/` (section 6.1.1), where a part of a rule that no program
#: can show states the `clause` that says so and its `quote`.
PAIRED_REGISTERS = ("conformance-suite/implementor-only.json", "conformance-suite/readings")

_SPEC: dict[int, tuple[list[str], list]] = {}
_WORDS: dict[int, dict[str, list[str]]] = {}
#: The three-segment floor of this audit's citations: below it a clause region (`§2023:13.16`) ends at its first subclause
#: heading, so a quotation of the clause's rules is never inside it and every such pairing would read as misfiled.
FLOOR_SEGMENTS = 3


def _spec(edition: int) -> tuple[list[str], list]:
    """`edition`'s transcription as `cite.py` reads it — its lines and regions — loaded ONCE per process.

    ⛔ ONE CHECKER, CALLED IN-PROCESS. A pairing is not checked by spawning `cite.py
    --check` (and `--find`) as a fresh Python process that reloads the standard: that costs about 89 ms per pairing
    (843 processes took 75 of the audit's 79 s), while the audit's own logic costs about 3 s. `cite.check` and
    `cite.find` are the very functions the `cite.py` CLI calls, so the ruling is the same code either way."""
    if edition not in _SPEC:
        _SPEC[edition] = cite_mod.load(edition)
    return _SPEC[edition]


def _clause_words(edition: int) -> dict[str, list[str]]:
    """locator -> its own region as a WORD LIST, normalized the way `cite.py` compares, the
    line break a table cell prints (`<br>`) a space. Built once per edition."""
    if edition not in _WORDS:
        lines, regions = _spec(edition)
        out: dict[str, list[str]] = {}
        for n, _t, s, e in regions:
            out.setdefault(n, []).extend(cite_mod.norm(" ".join(lines[s:e]).replace("<br>", " ")).split())
        _WORDS[edition] = out
    return _WORDS[edition]


def elided_window(cited: citation.Citation, quote: str) -> int | None:
    """The length of the TIGHTEST window of the cited region's own words that carries `quote`'s words IN ORDER, or
    None when the quote is not an elision of anything the region says.

    Scanning from every start keeps this exact rather than greedy: a greedy left-to-right match can consume
    an early occurrence of a common word ("the") and then run to the end of the clause, making a genuine
    elision look like a scatter."""
    want = cite_mod.norm(quote).split()
    if len(want) < ELIDE_FLOOR:
        return None
    hay = _clause_words(cited.edition).get(cited.locator)
    if not hay:
        return None
    best = None
    for start in range(len(hay)):
        if hay[start] != want[0]:
            continue
        k, j = 1, start + 1
        while k < len(want) and j < len(hay):
            if hay[j] == want[k]:
                k += 1
            j += 1
        if k == len(want) and (best is None or j - start < best):
            best = j - start
    if best is None or best > len(want) * ELIDE_SLACK + 3:
        return None
    return best


def verdict_of(cited: citation.Citation, quote: str) -> tuple[str, str | int | None]:
    """THE ONE RULING on a (citation, quote) pairing — `("ok"|"misfiled"|"elided"|"absent", evidence)`, against the
    transcription of the edition the citation names.

    ⛔ A PURE FUNCTION SO THE SELF-TEST DRIVES THE SAME CODE THE GATE DOES. It was inlined in `scan`, and the
    self-test re-implemented the MISFILED half beside it in four lines of its own — which is how the ELIDED arm
    could be added to `scan` and be invisible to `--self-test`: a gate arm nothing had ever seen fire
    (`feedback_green_gates_arent_evidence`). One ruling, two callers."""
    # ⛔ THE CLAUSE HALF ONLY, ON PURPOSE: whether the quotation sits in the cited RULE (its ordinal, its
    # sub-item) is `audit_code_citations.py` RESOLVE's ruling, made by the same `cite.resolve` over every citation of the
    # repository, quoted or not, so the two audits never report one wrong rule number twice.
    lines, regions = _spec(cited.edition)
    region_only = dataclasses.replace(cited, rule=None)
    if cite_mod.resolve(region_only, quote).ok:
        return "ok", None
    code, out = cite_mod.find(lines, regions, quote, cited.edition)
    head = out[0].splitlines()[0].strip() if out else ""
    if code == 0 and head.startswith("§"):
        return "misfiled", head
    if (w := elided_window(cited, quote)) is not None:
        # A window no longer than the quotation is the quotation: a table cell broke it over the lines it prints.
        return ("ok", None) if w == len(cite_mod.norm(quote).split()) else ("elided", w)
    return "absent", None


def _cited(m: re.Match) -> citation.Citation | None:
    """The checkable citation a PAT/POST match carries: a well-formed one, of an edition whose transcription exists,
    at the three-segment floor. A malformed citation is `audit_code_citations.py`'s finding (CITATION), not this one."""
    return _checkable(citation.from_match(m))


def _checkable(cited: citation.Citation | None) -> citation.Citation | None:
    """`cited` when it is well-formed, of an edition whose transcription exists and at the three-segment floor."""
    if cited is None or cited.error or citation.transcription(cited.edition) is None:
        return None
    return cited if len(cited.locator.split(".")) >= FLOOR_SEGMENTS else None


def _leaves_parenthesis(gap: str) -> bool:
    """Whether the text between a citation and the quote after it closes a bracket the citation stands inside: then the
    citation closes the sentence before it (`"..." (§1985:VII.2.12.3 SR1), and ... "may only be used ..." (SR2)`) and the
    quote is another rule's, so the two are no prefix pairing (RESOLVE would read SR1 against
    SR2's text). It is that shape exactly: the bracket closes and the sentence goes on past a `,`, `;` or `.`; a
    parenthetical citation the quote follows at once (`(§2023:14.9.14.4 GR5a) "whichever ..."`) stays a pairing. The rule
    and the sub-item labels written against the citation (`GR6 b) 1.`, `8) b)`) are part of it: their brackets close
    nothing."""
    gap = _OWN_LABELS.sub("", gap, count=1)
    depth = 0
    for k, ch in enumerate(gap):
        depth += (ch in "([") - (ch in ")]")
        if depth < 0:
            return gap[k + 1:k + 2] in (",", ";", ".")
    return False


def names_another_rule(gap: str) -> bool:
    """Whether the text between a citation and the quote after it names another rule (`§1985:VI.6.19.4 GR3 puts ... and
    GR4 b moves it "as if ..."`): the quote is that rule's. The pairing still holds the CLAUSE (a bare `GR4` is the
    citation's clause), so this audit keeps it; RESOLVE, which checks the rule, reads the citation without the quote."""
    return _ANOTHER_RULE.search(_OWN_LABELS.sub("", gap, count=1)) is not None


#: A rule designator written in prose (`GR4`, `SR 2`, `RV1`).
_ANOTHER_RULE = re.compile(r"\b(?:GR|SR|AR|RV)\s?L?\d")
#: The rule designator and sub-item labels that follow a citation's locator (`SR1`, `GRL2.1`, `GR6 b) 1.`, `8) b)`).
_OWN_LABELS = re.compile(r"^(?:\s*(?:(?:GR|SR|AR|RV)\s?L?\d+(?:\.\d+)?[a-z0-9.]*|\(?[a-z0-9]{1,2}[.)]))*")


#: Any double-quoted fragment, whatever it says: a table cell is read as quoting the standard only when it holds ONE.
_ANY_QUOTE = re.compile(r'["“][^"”\n]+["”]')


def _cells(line: str) -> list[tuple[int, int]]:
    """The (start, end) of each cell of a markdown table row, the bars of a code span (`a | b`) kept inside their cell;
    empty when `line` is no row."""
    if not line.lstrip().startswith("|"):
        return []
    bars, in_code = [], False
    for k, ch in enumerate(line):
        if ch == "`":
            in_code = not in_code
        elif ch == "|" and not in_code and (k == 0 or line[k - 1] != "\\"):
            bars.append(k)
    return list(zip(bars, bars[1:]))


def _table_pairs(line: str) -> dict[tuple[int, int], tuple[citation.Citation | None, str, str]]:
    """THE TABLE FORM: a row writes a quotation in one cell and its citation in the NEXT, `| 85-1 | "each
    compiler accepts …" | §1985:IV.7.1 | … |`. A cell separator is neither a space nor a closing bracket, so neither order
    above read it, and a design doc whose tables carry the quotations it rests on (DESIGN-listing.md: 16 rows) had not one
    of them checked. The reading is the unambiguous one only: the quote cell holds ONE quotation and the citation cell
    ONE citation (a cell that quotes twice, or cites twice, says which quotation belongs to which citation only to its
    writer), and the quote is no one else's (a citation in the cell before it, the order rule's prefix form, wins)."""
    cells = _cells(line)
    if len(cells) < 2:
        return {}
    cites = list(citation.scan(line))
    out = {}
    for (lo, hi), (nlo, nhi) in zip(cells, cells[1:]):
        quotes = list(_ANY_QUOTE.finditer(line, lo, hi))
        here = [c for c in cites if nlo <= c.start and c.end <= nhi]
        before = [c for c in cites if lo <= c.start and c.end <= hi]
        if len(quotes) != 1 or before or len(here) != 1:
            continue
        text = quotes[0].group(0)[1:-1]
        # A cell that IS its quotation quotes the standard verbatim, capital opening and all (the lower-case floor of `QUOTED`
        # keeps a mid-sentence quotation a doc had to re-case out; a whole cell was not re-cased): its length floor alone applies.
        if QUOTED_ONLY.fullmatch(quotes[0].group(0)) is None and not (
                line[lo + 1:hi].strip() == quotes[0].group(0) and len(text) >= QUOTE_CELL_FLOOR):
            continue
        out[(quotes[0].start() + 1, quotes[0].end() - 1)] = (_checkable(here[0]), text, "table")
    return out


#: A whole quoted fragment `QUOTED` accepts (the lower-case opening and the length floor of a spec-prose quotation).
QUOTED_ONLY = re.compile(QUOTED)
#: The length floor (characters) of a quotation that fills its table cell: the 30 of `QUOTED`, for the same reason (below it
#: a quoted fragment is usually a defined TERM, and a term legitimately appears in many clauses).
QUOTE_CELL_FLOOR = 30


def citations(line: str):
    """Every checkable citation on ONE line, as (column, citation, quote, form), left to right.

    The POSTFIX form is resolved FIRST and its quote is then off limits to the prefix form: when both readings
    are available for one quoted fragment the citation written next to it wins, which is what makes
    `"a" §1.2.3, "b" §4.5.6` read as two citations rather than as one misfiling (citation-audit: example). A quote neither
    reads, in a table row, is paired with the citation in the cell after it (`_table_pairs`)."""
    if "§" not in line or ('"' not in line and "“" not in line):
        return   # no form without both marks, and most of the repository's three million lines have neither
    claimed: dict[tuple[int, int], tuple[citation.Citation | None, str, str]] = {}
    for m in POST.finditer(line):
        claimed[m.span("q")] = (_cited(m), m.group("q"), "postfix")
    found = dict(claimed)
    for m in PAT.finditer(line):
        if m.span("q") not in claimed and not _leaves_parenthesis(line[m.end("cite"):m.start("q")]):
            found[m.span("q")] = (_cited(m), m.group("q"), "prefix")
    for span, pair in _table_pairs(line).items():
        found.setdefault(span, pair)
    for span in sorted(found):
        cited, quote, form = found[span]
        # A quotation of fewer than `cite.MIN_WORDS` real words proves nothing about where it was taken from (it may be
        # the one rule of every edition), so it is no checkable quotation: its citation is RESOLVE's alone.
        if (cited is not None and not any(t in quote for t in NOT_VERBATIM)
                and len(cite_mod.real_words(cite_mod.norm(quote))) >= cite_mod.MIN_WORDS):
            yield span[0], cited, quote, form


def scan(paths, elided_out: list | None = None):
    """(misfiled, absent, ok) over `paths`, EVERY SITE reported and every distinct pairing checked ONCE.
    `elided_out`, when given, collects the ELIDED subset of `absent` — see `elided_window`. A finding names the
    citation in its edition form (`2023:14.9.7.3`, printed after a `§`).

    ⛔ ONE VERDICT PER PAIRING, ONE REPORT PER SITE. Deduplicating the
    REPORT hid siblings: the `§2023:15.38.1 "depends on the type of argument-1"` pairing lives in three files, and a
    reader of the one reported line had no way to know the other two existed — precisely the sweep CLAUDE.md
    rule 4 demands, defeated by the tool. The ruling (`verdict_of`) is still made once per pairing, which is the
    part that costs anything."""
    verdict: dict[tuple[int, str, str], tuple[str, str | int | None]] = {}
    misfiled: list[tuple[str, int, str, str, str, str]] = []
    absent: list[tuple[str, int, str, str, str]] = []
    ok = 0
    for doc in paths:
        try:
            lines = doc.read_text(encoding="utf-8").splitlines()
        except OSError:
            continue
        if MARKER in "\n".join(lines[:40]):
            continue
        rel = str(doc.relative_to(REPO) if doc.is_relative_to(REPO) else doc).replace("\\", "/")
        for n, line in enumerate(lines, 1):
            for _col, cited, quote, form in citations(line):
                key = (cited.edition, cited.locator, quote)
                if key not in verdict:
                    verdict[key] = verdict_of(cited, quote)
                kind, evidence = verdict[key]
                shown = f"{cited.edition}:{cited.locator}"
                if kind == "ok":
                    ok += 1
                elif kind == "misfiled":
                    misfiled.append((rel, n, shown, quote, str(evidence), form))
                else:
                    absent.append((rel, n, shown, quote, form))
                    if elided_out is not None and kind == "elided":
                        elided_out.append((rel, n, shown, quote, int(evidence), form))
    return misfiled, absent, ok


def readable_rows(line: str) -> bool:
    """Whether a table row carries a quotation this audit reads (`QUOTED`) and a citation it can check, in one row."""
    return bool(_cells(line)) and QUOTED_ROW.search(line) is not None and any(
        _checkable(c) is not None for c in citation.scan(line))


#: A quotation of the shape `QUOTED` accepts, anywhere in a row.
QUOTED_ROW = re.compile(QUOTED)


#: How many such rows make a SECTION of quoted table rows, the shape a doc builds its argument on (DESIGN-listing.md: 16,
#: DESIGN-external-repository.md: 25). Below it a row is a coincidence of a quotation and a citation in one table (a cell
#: that quotes a diagnostic message, a work note's evidence column), which no pairing rule is owed.
UNREAD_FLOOR_ROWS = 4


def unread_docs(paths) -> list[tuple[str, int]]:
    """(file, rows) for every doc that has table rows quoting the standard beside a checkable citation (`readable_rows`),
    at least `UNREAD_FLOOR_ROWS` of them, and yet pairs NOT ONE citation: a shape the audit cannot read is a red, never
    a silence (a design doc whose 16 quoted rows pair with nothing would otherwise count as scanned)."""
    out = []
    for doc in paths:
        try:
            lines = doc.read_text(encoding="utf-8").splitlines()
        except OSError:
            continue
        if MARKER in "\n".join(lines[:40]):
            continue
        rows = sum(readable_rows(line) for line in lines)
        if rows >= UNREAD_FLOOR_ROWS and not any(True for line in lines for _ in citations(line)):
            out.append((str(doc.relative_to(REPO) if doc.is_relative_to(REPO) else doc).replace("\\", "/"), rows))
    return out


#: ⛔ A GATE THAT HAS NEVER BEEN SEEN TO FAIL IS NOT EVIDENCE (the sibling audit's `--self-test` doctrine, and
#: `feedback_prove_the_watchdog_fails`). Each line below is fed through the real `citations()` + `cite.py`, and
#: each defect is paired with its REPAIRED twin, which must be silent. The postfix legs matter most: reading a
#: second citation ORDER is a WIDENING, and a widening that has never been seen to fire is not a widening.
#: ⛔ AND THE ARM EACH CASE IS ABOUT IS NAMED, not merely "a finding". `--self-test` does not assert a BOOLEAN,
#: because an arm added to `scan` and driven by nothing would leave every existing case passing and the
#: self-test printing PASS with the new arm never seen to fire. A case says WHICH ruling it
#: expects, so an arm that stops firing fails the case that names it rather than falling through to another.
SELF_TEST = [
    ("prefix, misfiled", "misfiled",
     'The COMMIT statement (ISO §2023:8.6.6) "shall not be specified in the input or output procedure of a MERGE"'),
    ("prefix, correct", None,
     'The COMMIT statement (ISO §2023:14.9.7.3) "shall not be specified in the input or output procedure of a MERGE"'),
    ("postfix, misfiled", "misfiled",
     'It "shall not be specified in the input or output procedure of a MERGE" (§2023:8.6.6), it says.'),
    ("postfix, correct", None,
     'It "shall not be specified in the input or output procedure of a MERGE" (§2023:14.9.7.3), it says.'),
    # ⛔ THE ELIDED ARM'S OWN DEFECT, verbatim from `EmitterState.cs:29` and
    # `ControlFlowEmitter.cs:70`: the right clause, the right rule, and quotation marks around words the
    # standard does not contain in that order — "and as yet" dropped out of the middle. `--check` FAILS on it and
    # `--find` locates it nowhere, so without the ELIDED arm both audits report zero.
    ("elided quotation", "elided",
     'an EXIT PERFORM targets (§2023:14.9.14.4 GR5a) "the most closely preceding, unterminated inline PERFORM"'),
    ("elided quotation, repaired", None,
     'an EXIT PERFORM targets (§2023:14.9.14.4 GR5a) "the most closely preceding, and as yet unterminated, inline '
     'PERFORM"'),
    # ⛔ AND THE PARAPHRASE THE ARM MUST NOT CLAIM. ELIDED is gateable only because a paraphrase cannot pass it:
    # its words are not in the clause IN ORDER. This one says what GR5a says, in other words, and lands in
    # `absent` where it belongs — the bucket this audit deliberately does not gate on.
    ("paraphrase, not an elision", "absent",
     'an EXIT PERFORM targets (§2023:14.9.14.4 GR5a) "whichever inline PERFORM is innermost at that point"'),
    # ⛔ THE FALSE POSITIVE THE ORDER RULE EXISTS TO STOP: two postfix citations in one parenthesis, where the
    # prefix reading pairs each quote with the PREVIOUS quote's clause. Both pairings here are correct.
    ("postfix pair, both correct", None,
     'the wordings differ ("depends on the type of argument-1" §2023:15.39.1, "depends upon the argument types" '
     '§2023:15.18.1) and a prose key found ten of twenty'),
    # ⛔ AND THE ASIDE, which is not a citation of the quote at all: §2023:13.18.29 is where GROUP-USAGE is defined,
    # the quote is §2023:8.5.2.10's. Reading it as the source would accuse a note that is correct.
    ("postfix aside, not a citation", None,
     'a group of category national as one "described with a GROUP-USAGE clause with the NATIONAL phrase" '
     '(§2023:13.18.29 — and my first draft cited §2023:13.18.27)'),
    # ⛔ AND THE CLAUSE NUMBER TAKEN WHOLE: without `(?!\.\d)` this reads as a citation of §2023:12.3.7 and reports a
    # correct citation as one level short.
    ("postfix with a rule designator", None,
     '"specified with the LOCALE phrase" (§2023:12.3.7.3 SR16g / SR17d) — of EITHER class'),
    # ⛔ THE EDITION FORM reads the same way, and a 1985 citation is checked against the 1985
    # transcription, its paragraph inside its own section.
    ("edition form, prefix, misfiled", "misfiled",
     'The COMMIT statement (§2023:8.6.6) "shall not be specified in the input or output procedure of a MERGE"'),
    ("edition form, postfix, correct", None,
     'It "shall not be specified in the input or output procedure of a MERGE" (§2023:14.9.7.3 SR2), it says.'),
    # ⛔ A CITATION THAT CLOSES ITS OWN SENTENCE IS NOT THE NEXT QUOTE'S (`_leaves_parenthesis`):
    # read as a prefix pairing, 14.9.7.3 would be blamed for EXIT PERFORM's words, which are §2023:14.9.14.4's.
    ("a citation closing its sentence, not the next quote's", None,
     'It "shall not be specified in the input or output procedure of a MERGE" (§2023:14.9.7.3 SR2), and EXIT PERFORM '
     '"the most closely preceding, and as yet unterminated, inline PERFORM" (GR5a)'),
    # ⛔ THE TABLE FORM: the quotation in one cell, its citation in the next. A row whose citation is
    # the wrong clause is a misfiling like any other; the repaired twin is silent; a cell that quotes twice is
    # ambiguous and read as neither, and a citation in the cell BEFORE the quote keeps the order rule's prefix reading.
    ("a cell that breaks its line inside the quotation", None,
     'A name (§2014:5.2.3) "including qualification and subscription if needed" is one'),
    ("table form, misfiled", "misfiled",
     '| 85-9 | "shall not be specified in the input or output procedure of a MERGE" | §2023:8.6.6 | x |'),
    ("table form, correct", None,
     '| 85-9 | "shall not be specified in the input or output procedure of a MERGE" | §2023:14.9.7.3 | x |'),
    ("table form, a cell that quotes twice", None,
     '| 85-9 | "the paragraph name identifies the source program, the object program" and "specifies the '
     'characteristics of a particular item of data" | §1985:VI.5.4.1 | x |'),
    ("table form, the quote follows its citation", None,
     '| §1985:VI.5.3.1 | "specifies the characteristics of a particular item of data" | §1985:VI.5.4.1 | x |'),
    ("1985, correct", None, 'Its entry (§1985:VI.5.3.1) "specifies the characteristics of a particular item of data"'),
    ("1985, misfiled", "misfiled",
     'Its entry (§1985:VI.5.4.1) "specifies the characteristics of a particular item of data"'),
]


def _register_entries(path: pathlib.Path) -> list[tuple[pathlib.Path, str, str, str]]:
    """(file, entry, citation, quote) for each pair of one paired register, a file or a directory of files."""
    if path.is_dir():
        held = ((f, json.loads(text)) for f in sorted(path.glob("*.json")) if '"clause"' in (text := f.read_text(encoding="utf-8")))
        return [(f, f"part {part.get('id')}", str(part["clause"]), str(part.get("quote", "")))
                for f, reading in held for part in reading["parts"] if "clause" in part]
    return [(path, key, str(entry.get("citation", "")), str(entry.get("quote", "")))
            for key, entry in json.loads(path.read_text(encoding="utf-8")).get("rows", {}).items()
            if not key.startswith("$") and isinstance(entry, dict)]


def unheld_pairs(paths) -> list[tuple[str, str, str, str]]:
    """(file, entry, citation, why) for each entry of the paired registers `paths` whose quotation the rule its citation
    names does not hold, or whose citation does not parse, and each register that is missing."""
    out: list[tuple[str, str, str, str]] = []

    def finding(path: pathlib.Path, key: str, text: str, why: str) -> None:
        out.append((str(path.relative_to(REPO) if path.is_relative_to(REPO) else path).replace("\\", "/"), key, text, why))

    for register in paths:
        if not register.exists():
            finding(register, "(the register)", "", "the paired register is missing")
            continue
        for path, key, text, quote in _register_entries(register):
            try:
                cited = citation.parse(text)
            except citation.CitationError as e:
                finding(path, key, text, f"does not parse: {e}")
                continue
            verdict = cite_mod.resolve(cited, quote)
            if not verdict.ok:
                finding(path, key, text, f"{verdict.kind}: {verdict.message}")
    return out


def self_test() -> int:
    ok = True
    for name, want_arm, line in SELF_TEST:
        got = []
        for _col, cited, quote, _form in citations(line):
            kind, _evidence = verdict_of(cited, quote)
            if kind != "ok":
                got.append((kind, f"§{cited.edition}:{cited.locator} \"{quote[:40]}\""))
        arms = {k for k, _ in got}
        good = (arms == {want_arm}) if want_arm else not arms
        ok &= good
        want = f"{want_arm:8}" if want_arm else "silent  "
        print(f"  {'ok  ' if good else 'FAIL'} {want} on {name}" + (f"  (got {got})" if not good else ""))
    # The whole-file opt-out is a SUPPRESSION, and a suppression that suppresses nothing is not one: the same
    # defect line must fire without the marker and be silent with it.
    import tempfile
    with tempfile.TemporaryDirectory() as d:
        p = pathlib.Path(d) / "note.md"
        defect = SELF_TEST[0][2]
        p.write_text(defect + "\n", encoding="utf-8", newline="\n")
        fires = bool(scan([p])[0])
        p.write_text(f"<!-- {MARKER} -->\n{defect}\n", encoding="utf-8", newline="\n")
        silent = not scan([p])[0]
    print(f"  {'ok  ' if fires else 'FAIL'} fires   on a file WITHOUT the {MARKER!r} marker")
    print(f"  {'ok  ' if silent else 'FAIL'} silent  on the same file WITH it")
    ok &= fires and silent
    # ⛔ THE RULING IS IN-PROCESS: a process spawned per pairing was 75 of the audit's 79 s. With
    # process creation made to fail, every ruling must still come back — from the one standard loaded once.
    import subprocess
    spawned: list[str] = []

    def refuse(*args, **kwargs):
        spawned.append(str(args[0] if args else kwargs.get("args"))[:80])
        raise RuntimeError("the audit spawned a process to check a citation")

    real_popen, subprocess.Popen = subprocess.Popen, refuse
    try:
        try:
            rulings = [verdict_of(c, q)[0] for _n, _w, line in SELF_TEST for _col, c, q, _f in citations(line)]
        except RuntimeError:
            rulings = []
    finally:
        subprocess.Popen = real_popen
    loaded_once = _spec(2023) is _spec(2023)
    inproc = not spawned and bool(rulings) and loaded_once
    print(f"  {'ok  ' if inproc else 'FAIL'} in-process: every ruling made with no process spawned, the standard "
          f"loaded once" + ("" if inproc else f"  (spawned {spawned[:1]}, {len(rulings)} rulings)"))
    ok &= inproc
    # ⛔ AND A DOC THE AUDIT CANNOT READ IS A FINDING (`unread_docs`): a table of quoted rows whose cells pair with
    # nothing is reported, the same table once a pairing exists is not.
    with tempfile.TemporaryDirectory() as d:
        unread = pathlib.Path(d) / "design.md"
        unread.write_text('| a | "specifies the characteristics of a particular item of data" and "the paragraph name '
                          'identifies the source program" | §1985:VI.5.3.1 |\n' * UNREAD_FLOOR_ROWS,
                          encoding="utf-8", newline="\n")
        read = pathlib.Path(d) / "read.md"
        read.write_text('| a | "specifies the characteristics of a particular item of data" | §1985:VI.5.3.1 |\n'
                        * UNREAD_FLOOR_ROWS, encoding="utf-8", newline="\n")
        found = unread_docs([unread, read])
    seen = len(found) == 1 and found[0][0].endswith("design.md")
    print(f"  {'ok  ' if seen else 'FAIL'} UNREAD fires on a doc whose quoted table rows pair with nothing, "
          f"silent on one that pairs" + ("" if seen else f"  (got {found})"))
    ok &= seen
    # ⛔ A PAIRED REGISTER'S EVERY PAIR MUST HOLD (`unheld_pairs`): a quote its rule holds passes; a quote the rule lacks,
    # the right quote under another rule's citation, and a citation that does not parse are each reported.
    with tempfile.TemporaryDirectory() as d:
        reg = pathlib.Path(d) / "implementor-only.json"
        held = "contain symbolic names designating queues"
        reg.write_text(json.dumps({"rows": {
            "$comment": "not an entry",
            "good": {"citation": "§1985:XIV.2.2.4 GR4", "quote": held},
            "misquote": {"citation": "§1985:XIV.2.2.4 GR4", "quote": "the zebra crossing is painted white"},
            "elsewhere": {"citation": "§1985:XIV.2.2.4 GR1", "quote": held},
            "unparsed": {"citation": "§1985:not a clause!!", "quote": held}}}),  # citation-audit: example
            encoding="utf-8", newline="\n")
        named = {key for _f, key, _c, _w in unheld_pairs([reg])}
        missing = [why for _f, _k, _c, why in unheld_pairs([pathlib.Path(d) / "absent.json"])]
        readings = pathlib.Path(d) / "readings"
        readings.mkdir()
        parts = {"open": {"id": "open"}, "good": {"id": "good", "clause": "§1985:XIV.2.2.4 GR4", "quote": held},
                 "misread": {"id": "misread", "clause": "§1985:XIV.2.2.4 GR4", "quote": "the zebra crossing is painted white"}}
        for name, part in parts.items():
            (readings / f"{name}.json").write_text(json.dumps({"parts": [part], "pairs": []}), encoding="utf-8", newline="\n")
        misread = [key for _f, key, _c, _w in unheld_pairs([readings])]
    pairs = named == {"misquote", "elsewhere", "unparsed"} and missing == ["the paired register is missing"] \
        and misread == ["part misread"]
    print(f"  {'ok  ' if pairs else 'FAIL'} PAIRS fires on a register's misquote, a quote under another rule, an "
          f"unparsed citation, a missing register and a reading's misquote, silent on a held pair"
          + ("" if pairs else f"  (got {sorted(named)}, {missing}, {misread})"))
    ok &= pairs
    print("SELF-TEST:", "PASS" if ok else "FAIL")
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="exit 1 on any finding (the gate)")
    ap.add_argument("--all", action="store_true", help="also list quotes found nowhere in the spec (noisy)")
    ap.add_argument("--self-test", action="store_true", help="prove the check fires on a real defect")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    # ⛔ SOURCE DOC-COMMENTS TOO, AND THE GLOB LIVES IN ONE PLACE. Scanning only docs/ measures half the prose:
    # an XML comment above the implementing method carries a citation at the same density and with the same
    # authority as the design doc, and is read by the same person for the same reason. PB3 proved it — the
    # fabricated "GR7 k3" survived a full docs/ sweep in THIRTEEN places across five source files, including the
    # comments on the one implementation that gets the rule right. `citation_corpus.all_files()` is that glob,
    # shared with `audit_code_citations.py` so a file cannot be covered by one citation rule and not the other.
    # ⛔ AND THE GOLDEN HEADERS ARE IN IT. A `.cob` fixture's header is where it records the rule it exists to
    # pin, and it quotes the standard to do so — `pb43_usage_bit_occupies_bits.cob` carried a FABRICATED
    # quotation of §2023:8.5.1.6.3 ("aligned at the first bit position of the first available byte"; the standard
    # says "Alignment of all other bit data items within a record, when a SYNCHRONIZED clause is not specified,
    # is at the first bit position of the first available byte"). Nothing was reading those headers.
    elided: list = []
    misfiled, absent, ok = scan(citation_corpus.all_files(), elided)

    print(f"{ok + len(misfiled) + len(absent)} verbatim-shaped citations checked · {ok} correct")
    print(f"⛔ {len(misfiled)} MISFILED (the text is real, the clause is wrong) — these are defects\n" if misfiled
          else "No citation is misfiled.\n")
    for rel, n, clause, quote, where, form in misfiled:
        print(f"  {rel}:{n} ({form})\n     says §{clause}  \"{quote[:70]}\"\n     really {where}\n")

    print(f"⛔ {len(elided)} ELIDED (the clause is right and the quotation marks are around words the "
          f"standard does not contain in that order) — these are defects\n" if elided else "No quotation is elided.\n")
    for rel, n, clause, quote, window, form in elided:
        print(f"  {rel}:{n} ({form})\n     says §{clause}  \"{quote[:70]}\"\n"
              f"     §{clause} carries those {len(cite_mod.norm(quote).split())} words in order "
              f"across {window} — run `cite.py --find` on a fragment and quote what it prints\n")

    unread = unread_docs(citation_corpus.all_files())
    print(f"⛔ {len(unread)} UNREAD (a doc whose table rows quote the standard beside a citation, and not one of them is "
          f"paired) — a shape this audit cannot read is a defect of the audit\n" if unread
          else "Every doc's quoted rows are paired.\n")
    for rel, rows in unread:
        print(f"  {rel}: {rows} quoted row(s), 0 citations paired\n")

    unheld = unheld_pairs([REPO / rel for rel in PAIRED_REGISTERS])
    print(f"⛔ {len(unheld)} UNHELD (a register entry whose quotation the rule it cites does not hold) — these are "
          f"defects\n" if unheld else "Every register pair holds.\n")
    for rel, key, text, why in unheld:
        print(f"  {rel}: {key}\n     cites {text}: {why}\n")

    if args.all:
        print(f"\n— {len(absent)} quote(s) not found anywhere in the spec. MOSTLY NOT DEFECTS: a doc quotes labels")
        print("  and paraphrases as well as spec text, and nothing distinguishes them mechanically. Eyeball only.\n")
        for rel, n, clause, quote, _form in absent:
            print(f"  {rel}:{n}: §{clause} \"{quote[:70]}\"")

    return 1 if ((misfiled or elided or unread or unheld) and args.check) else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
