#!/usr/bin/env python3
"""A citation must name the construct its comment is about — the check `cite.py` cannot make for you.

    python scripts/spec/audit_code_citations.py            # report
    python scripts/spec/audit_code_citations.py --check    # exit 1 on any finding
    python scripts/spec/audit_code_citations.py --agreement  # AGREEMENT alone, in seconds; exit 1 on a finding (doc_audits runs it)
    python scripts/spec/audit_code_citations.py --self-test  # prove each check FAILS on a known defect

⛔ WHY THIS EXISTS, AND WHY `cite.py` AND `audit_doc_citations.py` CANNOT SEE THIS DEFECT.
`cite.py --check "§2023:<clause>" "<text>"` answers "is this sentence inside that clause". `audit_doc_citations.py`
answers "the quoted fragment is real — is it filed under the right clause". Both need a QUOTE. The commonest
citation in this repository has none: a statement-header comment (`// MOVE (§2023:14.9.24)`), a lexer rule
(`// COBOL-2002 ROUNDED MODE names (ISO §14.9.4)`), a `<summary>` naming a clause and nothing else. Those carry
the *clause number* and the *construct name* and no quoted text at all, so nothing checked them — and by
2026-09 twenty-eight of them were wrong. Every one of the eight hand-verified first cases named a VALID clause
belonging to a DIFFERENT REAL STATEMENT (`MOVE (§2023:14.9.24)` — §2023:14.9.24 is MERGE), so nothing that merely asks
"does this clause exist" could see any of them either. It had a measured consumer: the Phase-B dossier ranks a `.g4` rule against a subject partly
BY THE CLAUSE ITS COMMENT CITES, so `phase_b_batch.py 14.9.25` (MOVE) handed an adjudicator `openFileSpec` as
evidence about MOVE.

THE CHECKS, each narrow on purpose:

  PHANTOM   — the citation names a clause the standard does not have (§8.3.1.2, §8.8.4.1.1, §8.3.3.7 were cited
              ~120 times between them). A citation in the edition form
              (`§2023:13.18.35.4`, `§1985:VI.5.3.2`; `scripts/spec/citation.py`) is checked against
              its own edition's transcription, whatever its shape. A BARE `§N` is no citation, but a bare number
              the 2023 standard does not have is still a phantom when ISO-SHAPED — at least three dot-separated
              segments under a real top-level clause — because a design doc legitimately writes "§4.2" and "§14.4"
              about its OWN sections and those are not citations of the standard.

  CITATION  — a malformed edition-form citation: an edition the format does not have (`§5000:`), or a locator
              of the wrong shape for its edition (`§2023:VI.5`, `§1985:5.3.2`).

  BARE      — a bare `§N` that names a clause of the 2023 standard and no document of the
              repository's own (`citation.bare_standard`): a citation of the standard carries its edition.

  CONFORMANCE — a citation of the conformance statement by section (`CONFORMANCE.md §3.2`) or anchor
              (`CONFORMANCE.md#DOC-A.1-56`) names a section directory or an entry key of `docs/conformance/`
              (`conformance_source`). It turned on with no baseline after its debt was burned down: eleven sites had
              written the standard's clause 4.2.16 as if it were a section of the statement. A template (an anchor
              followed by `<` or `{`) and a work-register note's body (its owner's history) are not its population.

  RESOLVE   — every edition-form citation of every edition, through `cite.resolve`, the one checker:
              the rule list of the cited kind, the ordinal, the sub-item path, `Format n`, `Table n`, and a paired
              quotation inside the cited rule. Until it, a 1985 rule number was checked by nothing (`§1985:XI.4.4.4
              GR99` passed this audit and `cite.py --check`). It reads PHANTOM's population and the inventory's store
              records; the citations it refused when it was added are its BASELINE (`RESOLVE_BASELINE`), which it
              does not report. It reads every designator of a rule chain (`GR6/GR8`, `citation.chain`), each against the
              clause the chain names. The ordinal family below has no FORMAT, RULE, SUBITEM or QUOTE-RULE arm:
              those questions are asked once, for every edition, by RESOLVE, whose quotation floor is
              `cite.MIN_WORDS` (four real words); a shorter quotation passes only as the whole text of the one unit
              its designator names.

  AGREEMENT — the edition slots of the `EditionInfo.Cite` family's calls in `src/` (`edition_cite_sites`): a 2002 or
              2014 citation that is not the one the same-words chain derives for the call's 2023 citation
              (AGREEMENT-CHAIN), sites of one 2023 rule that name different counterparts where the chain derives none
              (AGREEMENT-SITES), and a slot that prints another edition's citation (AGREEMENT-EDITION). A difference
              the texts justify is listed with its reason in `data/cite-agreement.json`; an entry no site uses is
              AGREEMENT-STALE. Calls with a computed slot are not compared, and the report counts them.

  SUBJECT   — the cited clause's catalog subject is a NAMED construct (`MERGE statement`, `HIGHLIGHT clause`,
              `ROUNDED phrase`) whose name appears NOWHERE in the citation's context, while the context DOES name
              another construct that has a clause of its own. That is the exact `MOVE (§2023:14.9.24)` shape.

  HEADER    — a definition-header comment (`MOVE (§2023:14.9.24)`, `LINAGE clause (ISO §2023:13.16)`, `IS GLOBAL
              (§2023:13.18.23)`) names a construct and then cites a clause that is neither that construct's own clause
              nor anything under it. Sharper than SUBJECT, and it catches the case SUBJECT structurally cannot:
              a wrong clause whose own subject is not a named construct (§2023:13.16 is "Data description entry", so
              `LINAGE clause (ISO §2023:13.16)` has no wrong CONSTRUCT to notice — only a wrong ANSWER).

  THE ORDINAL FAMILY — the clause is RIGHT and the number INSIDE it is wrong. A format number
  that does not exist, a rule number the clause lacks, a sub-item it lacks and a quotation that sits under another
  rule are `cite.resolve`'s (RESOLVE above). Two sub-checks stay, because they ask what RESOLVE
  does not, each EXACT, resolved against the standard's own lists and never scored or guessed:

  FORMAT-RULE — `§2023:14.9.39 Format 4 … GR12`, where the standard's own `FORMAT n` banners partition the rule
              block and rule 12 sits under FORMAT 7. The banners (`ALL FORMATS`, `FORMATS 1 AND 2`, `FORMAT 10`)
              are printed in the rule block itself, so this pairing is decidable with no heuristic at all.
  FORMAT-NAME — the context NAMES a format of the cited clause verbatim ("data-pointer assignment") and cites a
              different ordinal. §2023:14.9.39 was the measured case: eleven sites called the data-pointer slice
              "Format 4", which is condition-setting, and two of them were the text of COBOL0869.

  THE DIAGNOSTIC-STRING FAMILY — the checks above ask whether a citation is WRONG. These two ask
  whether it can be RESOLVED AT ALL, and they run only inside a C# string literal in `src/`, because that is
  where a citation is read alone by a user with no derivation beside it and no way to supply a missing level.

  DIAG-NO-RULE — a rule KIND with no ordinal: `(ISO §2023:14.9.18 SR)`, `(ISO §2023:11.8 SR)`. It names no rule, so it can
              be neither confirmed nor refuted; `cite.py` has nothing to resolve. Five such sites shipped in
              message text. The scope is what makes it gateable: the same shape is 2683 sites tree-wide in
              PROSE (`§2023:13.5.3 SR 1`, the row id `SR-14.9.28.3-2`, "the 1561-1563 SR band").
  DIAG-UNQUALIFIED — the clause carries no rule block of that kind of its own while a CHILD does: `§14.9.39 SR17`,
              where the syntax rules are §2023:14.9.39.3. RESOLVE refuses that everywhere;
              this arm says why in a message, which the user is sent to look up. It gates under `--check`.

  CONSTRUCT-CODE — a `citation` of a row of `tests/version-matrix/constructs/` NAMES CODE OR PROJECT
              HISTORY: a C# member (`CopyProcessor.GateCopyPhrase`), a grammar rule (`repositoryEntry`), a file
              (`CobolParserCore.g4:487`), an emit-site or gate pointer, a "LIVE as of the Phase-3 spine" status, a
              DEVLOG or kb/Work id, a VCR row, a diagnostic code, a register remark ("modeled at 85", "companion of
              <row>") or a transcription note ("rendered, folio 78"). `ConstructRegistry` interpolates `({citation})` into the edition-gate diagnostic
              ("... requires COBOL-2002 (targeting COBOL-85) - ... (ISO 14.9.13.2 ...; bind-site gate
              (DataBinder.TryResolveRangeAlphabet))"), so a member moved by a refactor edited a message a user reads,
              and a deleted member left a citation pointing nowhere. A construct citation names the standard's rule
              and nothing else (the VCR row that records the edition change is the row's `vcr` field); where the code that gates the
              construct lives is found by the construct's id and its diagnostic code, never by a pointer in a message.
              Unlike the checks above this one reads DATA, not comment text: the `citation` field of every row and of
              its `directiveOperand` / `directivePlacement` blocks.

⛔ THE ORDINAL FAMILY IS LINE-BASED, LIKE PHANTOM, AND THAT IS THE POINT. The checks above read only COMMENT
text, so a citation inside a DIAGNOSTIC MESSAGE STRING — the citation a user actually reads — was covered by
nothing. An ordinal check needs no comment convention, so it
runs over every line of every file that carries citations, and the message strings come under the gate with the
comments.

⚠ THE ORDINAL CHECKS NEED `specs/ISO_COBOL_2023.md` — the catalog knows which rules it HARVESTED, which is not the
same question as which rules the standard prints (it carries a `parse_gaps` count for that very reason), so the
standard's own text is what every ordinal is resolved against and what vetoes a finding. Without it `--check`
REFUSES (exit 2), exactly as PHANTOM does — see the last note.

⚠ EVERY CHECK FAILS `--check`. A check named in `MEASURED_BACKLOG` (empty now) reports without failing `--check`;
`--check-all` fails on those too.

⚠ THE CONTEXT IS THE COMMENT BLOCK PLUS THE DECLARATION IT INTRODUCES, not the single line, and that is what
makes SUBJECT quiet enough to gate on. A first draft matched line-by-line and reported 92 candidates of which 64
were correct citations whose construct was simply named two lines up (`// VALUE Clause …` then `// Format 3
(§2023:13.18.63): WHEN SET TO FALSE …`) or in the rule name below (`valueClause`). Reading the block and the
identifier takes the noise out without weakening the signal: all 28 real defects survive it.

⚠ IT NEEDS `specs/ISO_COBOL_2023.md` FOR PHANTOM AND THE ORDINAL FAMILY. The clause universe is the standard's own
headings; the catalog is derived and has a block only where a clause carries numbered rules, so it cannot answer
"does this clause exist" without inventing phantoms of its own. The Markdown standard is TRACKED in this
repository (only the licensed PDF is in the private submodule), so a checkout without it is broken, and `--check`
REFUSES with exit 2 rather than skip half its checks and print a green — it gates CI's `audits` job on every push
, where a partial green would be read as a whole one.
"""
from __future__ import annotations

import argparse
import dataclasses
import functools
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import citation_corpus  # noqa: E402
import conformance_source  # noqa: E402  (the conformance statement's sources: their section directories)
import cite as cite_mod  # noqa: E402  — THE one reader of the standard's printed rule paths (CLAUDE.md rule 1)
import citation  # noqa: E402  — THE one citation format and its parser
import construct_store  # noqa: E402  (the construct catalogue, one file per construct, kb/Work PB5110)
import edition_cite_sites  # noqa: E402  (AGREEMENT: the Cite-family calls' edition slots)
from spec_headings import GENERAL_FORMAT_TITLE  # noqa: E402  — THE one spelling of the heading
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

REPO = citation_corpus.REPO
import spec_pdf  # noqa: E402  (scripts/spec: the one edition table)
SPEC = spec_pdf.markdown(2023)
import inventory_schema  # noqa: E402  (the 2023 catalog: its edition in the schema's `editions.of`, the one home)
CATALOG_2023 = inventory_schema.edition(2023)

def cited_2023(text: str) -> list[str]:
    """The clauses of the 2023 standard `text` cites, left to right, read by the one citation parser
    (`citation.scan`): the SUBJECT/HEADER/ordinal checks measure against the 2023 rule catalog, so a
    citation of another edition is not theirs. Two segments count here (`§2023:13.16` is a real clause, cited as one);
    PHANTOM's bare reading additionally demands three — see the module docstring."""
    return [c.locator for c in citation.scan(text) if c.edition == 2023 and not c.error]

#: ⛔ AND A PHANTOM THAT IS BEING REPORTED AS A PHANTOM IS NOT A DEFECT. The repairs for this very family leave
#: behind the sentence that records them — "the old comment cited a §8.3.3.7 the standard does not have",
#: "`cite.py --check 8.4.2.4` → there is no clause", "the third premise cited §8.8.4.1.1 before the repair".
#: Flagging those would make the audit permanently red on its own fix, and would push the next author to DELETE
#: the forensic record to get the gate green — the worst possible incentive.
NAMED_AS_WRONG = re.compile(
    r"(?i)does not (?:exist|have)|no such clause|there is no clause|phantom|used to cite|mis-?cit"
    r"|nonexistent|non-existent|wrong-?\s?§|is not a clause|citations? repaired|fabricat"
    r"ed|A CLAUSE THAT DOES NOT|inherited[- ]citation|but Format \d+ is|names nothing")
#: The heading form `NAME statement` / `NAME clause` / `NAME phrase` / `NAME paragraph`. The name is a COBOL
#: word: upper case, digits and hyphens (GROUP-USAGE, PROGRAM-ID, BLANK WHEN ZERO, ALTERNATE RECORD KEY).
NAMED = re.compile(r"^((?:[A-Z][A-Z0-9-]*)(?:\s+[A-Z][A-Z0-9-]*)*)\s+"
                   r"(statement|clause|phrase|paragraph|section|division|directive|function)\b")
#: A construct word as it appears in prose. Hyphens are part of the word; `SET` must not match `OFFSET`.
WORD = re.compile(r"(?<![A-Za-z0-9-])([A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*)(?![A-Za-z0-9-])")
#: The DEFINITION-HEADER shape: a construct name at the head of the comment, then a citation close behind it.
HEADER = re.compile(r"^\W*(?:ISO\s+)?(?:COBOL-\d{2,4}\s+)?"
                    r"((?:[A-Z][A-Z0-9-]{2,})(?:\s+[A-Z][A-Z0-9-]+)?)"
                    r"[^§\n]{0,60}?" + citation.MARK_2023 + r"\d")

#: A suite test's METADATA BLOCK, from `*>--- conformance-case` to `*>---` (conformance-suite/README.md, "A test";
#: read by conformance-suite/harness/generate.py): machine metadata, not prose. A `.cob` comment's HEAD and SUBJECT
#: are read after it; left in place, its `--- conformance-case` line is the head every suite test opens with, and
#: the HEADER check was silently disabled on all of them (the corpus's `*> reject-at:` line had
#: the same effect on every negative fixture), while its `rules:` line, a list of rule ids, would read as SUBJECT.
METADATA_OPEN = re.compile(r"^\s*---\s*conformance-case\s*$")
METADATA_CLOSE = re.compile(r"^\s*---\s*$")


def without_metadata(parts: list[str]) -> list[str]:
    """A `.cob` comment block's lines with the suite metadata block (`METADATA_OPEN` .. `METADATA_CLOSE`) removed."""
    out: list[str] = []
    inside = False
    for p in parts:
        if not inside and METADATA_OPEN.match(p):
            inside = True
        elif inside:
            inside = not METADATA_CLOSE.match(p)
        else:
            out.append(p)
    return out

#: Words that make a two-word header name a STRUCTURE rather than a construct (see the HEADER check).
STRUCTURAL = {"SECTION", "DIVISION", "PARAGRAPH", "ENTRY", "SENTENCE", "HEADING", "FOOTING"}

#: A file that NAMES phantom clauses on purpose declares itself with this marker in its first 40 lines.
MARKER = "audit-code-citations: names-phantoms"

COMMENT = {
    ".g4": re.compile(r"//(.*)$"),
    ".cs": re.compile(r"//(.*)$"),
    ".cob": re.compile(r"\*>(.*)$"),
}
#: camelCase / PascalCase identifiers SPLIT INTO WORDS, so `constantRecordClause` names CONSTANT and
#: `roundedPhrase` names ROUNDED. ⛔ The first version matched the identifier WHOLE
#: (`[A-Za-z][A-Za-z0-9]*`), which is not a split at all — `CONSTANTRECORDCLAUSE` contains no word
#: boundary, so the construct-name test could never match it and the audit reported a rule as not
#: naming the construct its own name spells out.
IDENT = re.compile(r"[A-Z]+(?![a-z])|[A-Z]?[a-z0-9]+")


def spec_clauses() -> set[str] | None:
    """Every clause number the standard actually has, or None when the private submodule is absent."""
    if not SPEC.exists():
        return None
    head = re.compile(r"^#{2,6}\s+([0-9]+(?:\.[0-9]+)*|[A-Z](?:\.[0-9]+)+)(?:\s|$)")
    return {m.group(1) for line in SPEC.read_text(encoding="utf-8").splitlines()
            if (m := head.match(line))}


def catalog_subjects() -> dict[str, str]:
    """clause -> the construct heading it belongs to, from the derived rule catalog (committed, so this half
    of the audit runs with no submodule). A rule's `section` is the RULE block (`14.9.4.3`); its parent is the
    construct (`14.9.4`), and both are keyed here."""
    rules = CATALOG_2023.rules()
    seen: dict[str, set[str]] = {}
    for r in rules:
        for key in (r["section"], r["section"].rsplit(".", 1)[0]):
            seen.setdefault(key, set()).add(r["subject"])
    # An ambiguous key (two constructs claiming one clause) is evidence about the CATALOG, not about the code —
    # drop it rather than accuse a citation on a map we do not trust here.
    return {k: next(iter(v)) for k, v in seen.items() if len(v) == 1}


def construct_clause(subjects: dict[str, str]) -> dict[str, str]:
    """`MOVE` -> `14.9.25`, `ROUNDED` -> `14.7.4`, `GROUP-USAGE` -> `13.18.29`, `SAME AS` -> `13.18.49`.

    ⛔ A MULTI-WORD construct is keyed ONLY by its full name, never by its first word, and that is not tidiness —
    it is what stops the map from answering a different question. `SOURCE` names both the SOURCE clause
    (§2023:13.18.53) and the SOURCE FORMAT directive (§2023:7.3.24); `SAME` names the SAME clause (§2023:12.4.6.4) and the SAME
    AS clause (§2023:13.18.49). Letting a multi-word subject claim the bare word made the audit report
    `// SOURCE (§2023:13.18.53)` as citing the wrong clause — a correct citation accused on the tool's own ambiguity.
    Shortest clause still wins among genuine ties, so a construct keys to its own clause and not a subclause."""
    out: dict[str, str] = {}
    for clause, subj in subjects.items():
        if (m := NAMED.match(subj)) is None:
            continue
        name = m.group(1)
        prev = out.get(name)
        if prev is None or len(clause) < len(prev):
            out[name] = clause
    return out


#: How far a construct's NAME may sit from a citation about it and still count as named. A `.g4` file writes the
#: name once in a section banner and then several rules under it; a C# file writes it in the class `<summary>`.
#: ⚠ CALIBRATION, and it is what makes SUBJECT gateable: at 0 lines of lookback the check reported 2590
#: candidates, essentially all of them citations whose construct was named a few lines up. At 30/10 it reports
#: the real defects and little else, and every one of the 28 hand-adjudicated defects still fires.
BEFORE, AFTER = 30, 10


def blocks(path: pathlib.Path):
    """Yield (first_line_no, comment_parts, context_text, window_text) per contiguous comment block.

    CONTEXT is the block plus the line it introduces — the rule, method or field — with identifiers split into
    words so `roundedPhrase` counts as naming ROUNDED. It answers "what is this comment about".
    WINDOW is the surrounding ±BEFORE/AFTER lines. It answers the weaker "is this construct named anywhere near
    here at all", which is the question absence has to be judged on."""
    pat = COMMENT.get(path.suffix)
    if pat is None:
        return
    try:
        lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    except OSError:
        return
    i, n = 0, len(lines)
    while i < n:
        m = pat.search(lines[i])
        if not m:
            i += 1
            continue
        start, parts = i, []
        while i < n and (m := pat.search(lines[i])):
            parts.append(m.group(1))
            i += 1
        tail = ""
        j = i
        while j < n and j < i + 2:
            if lines[j].strip():
                tail = " ".join(IDENT.findall(lines[j])).upper()
                break
            j += 1
        # ⛔ A GOLDEN'S WINDOW IS THE WHOLE PROGRAM. Its citations live in one header block at the top
        # and the construct they name is written in the PROCEDURE DIVISION forty lines down; a ±30-line
        # window called every OO golden's `§2023:11.7 METHOD-ID` citation unnamed. A fixture is small and
        # about one thing, so the file IS the context.
        lo, hi = (0, n) if path.suffix == ".cob" else (max(0, start - BEFORE), min(n, i + AFTER))
        near = " ".join(lines[lo:hi])
        # Raw text (so a hyphenated name survives) PLUS its identifiers split into words (so `roundedPhrase`
        # counts), the whole thing upper-cased — a deliberately GENEROUS reading, since over-reading "named
        # nearby" can only SUPPRESS a finding, never invent one.
        window = (near + " " + " ".join(IDENT.findall(near))).upper()
        # ⛔ THE LABEL IS NOT THE WHOLE BLOCK IN A GOLDEN, AND TREATING IT AS ONE FLAGGED CORRECT
        # CITATIONS. The declaration-header convention binds the citation that NAMES this construct;
        # a `.cob` header goes on to ARGUE, and an argument legitimately cites other clauses —
        # `find_string_zero_length.cob` cites §2023:15.59.3/§2023:15.63.3/§2023:15.66.3/§2023:15.71.3/§2023:15.72.3/§2023:15.85.3 to
        # say those functions DO prohibit a zero-length literal and FIND-STRING does not, and every one
        # of those citations is right. Whether a quoted fragment belongs to the clause it is filed
        # under is `audit_doc_citations.py`'s question, not this one; existence is PHANTOM's, which
        # still reads the whole block. So SUBJECT/HEADER see the first citation-bearing LINE — the same
        # line HEADER already matched — and a `.g4`/`.cs` comment, which sits ON its declaration and is
        # short, is unchanged: the label is the whole block there.
        # SUBJECT reads the first CITATION-BEARING line; HEADER reads the first PROSE line (after the metadata), and
        # they are not the same line. Taking the citation-bearing one for HEADER too made a CONTINUATION
        # line read as a head: `oo_external_file_shared.cob` wraps "...shared between a PROGRAM and an /
        # OBJECT (§2023:13.18.22.4)", and the second line opens with a capitalised word followed by a citation,
        # which is exactly the header shape. HEADER wants the HEAD of the comment, so it gets the head —
        # skipping only the suite METADATA BLOCK (`without_metadata`), which is machine metadata and would
        # silently disable the check on every suite test, and read its `rules:` line as the label.
        label = parts
        head = parts
        if path.suffix == ".cob":
            prose = without_metadata(parts) or parts
            label = next(([p] for p in prose if cited_2023(p)), [])
            head = prose
        yield start + 1, parts, "\n".join(parts).upper() + "\n" + tail, window, label, head


def names_in(text: str) -> set[str]:
    return set(WORD.findall(text))


def _repair_record(line: str, c: citation.Citation) -> bool:
    """Whether `c` is the OLD side of a repair record's arrow: "§8.4.2.4 → §2023:8.4.3.3" (each side bare, in backticks
    or in quotes) records a repair, not a claim."""
    return re.match(r"[`\"”]?\s*(?:→|->)", line[c.end:c.end + 5]) is not None


def _reported(line: str, c: citation.Citation, prev: str) -> bool:
    """Whether the text around `c` REPORTS a wrong citation rather than making one (the exclusions PHANTOM cannot do
    without): a disclaimer on the line or the one above, a repair record's arrow, a quoted spelling."""
    if NAMED_AS_WRONG.search(line) or NAMED_AS_WRONG.search(prev):
        return True                                      # the text is REPORTING the phantom, not making it
    if _repair_record(line, c):
        return True
    return (line[c.start - 1:c.start] in ('"', "“", "`")
            and line[c.end:c.end + 1] in ('"', "”", "`"))   # `"§8.8.4.1.1"` — prose NAMING a spelling


def _phantoms(line: str, universe: set[str], skip: set[str] = frozenset(), prev: str = ""):
    """`(kind, citation, message)` for every citation on ONE line that names nothing — PHANTOM, or CITATION for a
    malformed edition-form one — with the exclusions the check cannot do without.

    An edition-form citation (`§2023:<clause>`, `§1985:<locator>`) is unambiguous, so it is validated against its own edition's
    transcription whatever its shape (`citation.validate`). A bare one is no citation (BARE refuses it when it names
    a 2023 clause), but a bare number the 2023 standard does not have is a PHANTOM when it is ISO-shaped and no
    document's name or other edition stands just left of it (`citation.names_another_text`). `prev` is the preceding line: prose wraps, and "swept the repo for the
    phantom clause / \"§8.8.4.1.1\"" puts the disclaimer and the citation on different lines."""
    for c in citation.scan(line, bare=True):
        shown = line[c.start:c.end].split(" ")[0] if c.error else f"§{c.edition}:{c.locator}"
        if c.error:
            if not _reported(line, c, prev):              # a doc naming the format's token: "the `§2023:` form"
                yield "CITATION", shown, c.error
            continue
        if not c.bare:
            problem = citation.validate(c)
            if problem is not None and not _reported(line, c, prev):
                yield "PHANTOM", shown, problem
            continue
        segs = c.locator.split(".")
        if len(segs) < 3 or not segs[0].isdigit() or not 1 <= int(segs[0]) <= 15:
            continue                                     # not ISO-shaped: a doc's own bare §4.2, a two-part bare §13.16 (citation-audit: example)
        if c.locator in universe or c.locator in skip:
            continue
        if citation.names_another_text(line, c, prev):
            continue                                    # "DESIGN-… §4.4.3", "COBOL-85 §4.3.3", an item label "§9.10.1-C2" (citation-audit: example)
        if not _reported(line, c, prev):
            yield "PHANTOM", c.locator, "the standard has no clause §" + c.locator


def _bares(line: str, universe: set[str], skip: set[str], prev: str):
    """BARE: a bare `§N` that `citation.bare_standard` classifies as a citation of the 2023
    standard must carry its edition."""
    for c in citation.scan(line, bare=True):
        if c.bare and citation.bare_standard(line, c, skip, universe, prev) and not _reported(line, c, prev):
            yield "BARE", c.locator, f"write §2023:{c.locator}: a citation of the standard carries its edition"


#: A Markdown heading that numbers the document's OWN section, written plain (`### 3.1 Shared state`) or with a section
#: sign (`### §3.1 Shared state`, DESIGN-cc-in-copy's style). An edition-form heading (`### §2023:14.9.27.3 SR2 (citation-audit: example)
#: measured`) is a citation of the standard, not a section of the document.
OWN_HEADING = re.compile(r"^#{1,6}\s+(?:§\s?)?(\d+(?:\.\d+)+)")


def own_sections(lines: list[str]) -> set[str]:
    """The section numbers a Markdown document heads itself: its bare `§N` of one of them is its own section."""
    return {m.group(1) for line in lines if (m := OWN_HEADING.match(line))}


@functools.lru_cache(maxsize=None)
def conformance_sections() -> frozenset[str]:
    """The conformance statement's section numbers: the directories its sources stand in (`docs/conformance/<n>/`)."""
    base = REPO / conformance_source.SOURCE_REL
    return frozenset(p.name for p in base.iterdir() if p.is_dir()) if base.is_dir() else frozenset()


#: A citation of the conformance statement by section or anchor (`CONFORMANCE.md §3.2`,
#: `CONFORMANCE.md#DRV-GR-14.9.5.4-11`). The anchor is matched possessively, and a TEMPLATE, an anchor followed at once by `<` or `{`
#: (`#DOC-A.1-<n>`, `#DRV-{rule-id}`), is a pattern a tool fills in, never a citation.
CONFORMANCE_CITE = re.compile(r"CONFORMANCE\.md,? §([0-9]+(?:\.[0-9]+)*)|CONFORMANCE\.md#([A-Za-z0-9._-]++)(?![<{])")

#: The bodies of the work register's notes and of the GnuCOBOL records are not the CONFORMANCE arm's population, nor RESOLVE's designator-form check's: a note's
#: prose is its owner's history (CLAUDE.md rule 8: a filed note is edited only by its owner), what it named then is not a
#: pointer a reader follows now, and a note REPORTS the wrong spellings it is about.
REGISTER_HISTORY = ("kb/Work/", "conformance-suite/gnucobol/")


@functools.lru_cache(maxsize=None)
def conformance_keys() -> frozenset[str]:
    """The conformance statement's keys, each an anchor (`conformance_source.Conformance.keys`)."""
    return conformance_source.load(REPO).keys()


def conformance_findings(rel: str, lines: list[str], sections: frozenset[str],
                         keys: frozenset[str]) -> list[tuple[str, str, str, str]]:
    """CONFORMANCE over ONE file's lines: every `CONFORMANCE.md §N` names a section the statement has, and every
    anchor after `CONFORMANCE.md#` one of its keys. The one implementation the audit and its self-test share."""
    if rel.startswith(REGISTER_HISTORY):
        return []
    out: list[tuple[str, str, str, str]] = []
    for n, line in enumerate(lines, 1):
        if "CONFORMANCE.md" not in line or citation.example(line):
            continue
        for m in CONFORMANCE_CITE.finditer(line):
            number, anchor = m.group(1), m.group(2)
            if number is not None and number.rstrip(".") not in sections:
                out.append(("CONFORMANCE", f"{rel}:{n}", m.group(0),
                            f"the conformance statement has no section {number.rstrip('.')} (its sections are the "
                            f"directories of docs/conformance/): name the standard's clause in edition form "
                            f"(§2023:<clause>), or the statement's section or key the sentence is about"))
            elif anchor is not None and anchor.rstrip(".") not in keys:
                out.append(("CONFORMANCE", f"{rel}:{n}", m.group(0),
                            f"the conformance statement has no entry keyed {anchor.rstrip('.')} (a key is the name of "
                            f"its file under docs/conformance/<section>/)"))
    return out


def phantom_scan(universe: set[str] | None):
    """PHANTOM, CITATION and BARE over EVERY file that carries a citation, source and prose alike — they need no
    context, so they have no false-positive problem outside code and there is no reason to leave the design docs
    unchecked (the §8.3.1.2 family lived in both; citation-audit: example)."""
    findings: list[tuple[str, str, str, str]] = []
    if universe is None:
        return findings
    # ⛔ THE TOOLING IS IN THE POPULATION, STRING LITERALS INCLUDED: a script that prints a bare
    # section sign before clause 4.2.16 (as `gen_ledger.py` would on the conformance ledger) is wrong, and an audit that
    # reads no script would stay green. Every line of a tooling file is read.
    for path in dict.fromkeys(citation_corpus.all_files() + citation_corpus.tooling_files()):
        try:
            lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            continue
        rel = path.relative_to(REPO).as_posix()
        findings += file_findings(rel, lines, universe)
        findings += conformance_findings(rel, lines, conformance_sections(), conformance_keys())
    return findings


def file_findings(rel: str, lines: list[str], universe: set[str]) -> list[tuple[str, str, str, str]]:
    """PHANTOM, CITATION and BARE over ONE file's lines (`rel` its repository path): the one implementation the audit
    and its self-test share."""
    # ⛔ THE ONE NOTE WHOSE SUBJECT *IS* THE PHANTOM FAMILY HAS TO BE ABLE TO NAME ITS MEMBERS. The
    # note that tabulates the phantoms is a table of "this clause number does not exist and here is what each site
    # meant"; every row spells a phantom, on purpose, and no per-line disclaimer survives being tabulated. A file may
    # therefore declare itself with the marker below, which says "the § spellings in here are QUOTED, not
    # asserted". It is a whole-file opt-out and it is visible in the file, so it cannot rot silently the
    # way a checked-in list of exempt SITES would.
    if MARKER in "\n".join(lines[:40]):
        return []
    # A design doc numbers its OWN sections and then points at them; those are not citations of anything. A source file
    # of the conformance statement is one entry of a document cut into files: its own sections are the
    # whole statement's, one directory each, never only the headings the file itself happens to hold.
    mine = own_sections(lines) if rel.endswith(".md") else set()
    if rel.startswith(conformance_source.SOURCE_REL + "/"):
        mine |= conformance_sections()
    out = []
    for i, line in enumerate(lines, 1):
        # A line carrying `citation.EXAMPLE_MARKER` shows the refused form on purpose.
        if "§" not in line or citation.example(line):
            continue
        prev = lines[i - 2] if i >= 2 else ""
        for kind, c, msg in [*_phantoms(line, universe, mine, prev), *_bares(line, universe, mine, prev)]:
            out.append((kind, f"{rel}:{i}", c, msg))
    return out


# ── RESOLVE: EVERY CITATION THROUGH THE ONE CHECKER ─────────────────────────────────────

#: ⛔ THE CHECKS ABOVE ASKED WHETHER A CLAUSE EXISTS; FOR A 1985 CITATION THAT WAS ALL ANYTHING ASKED. PHANTOM validates
#: the locator of every edition, and the ordinal family below resolves rule numbers of the 2023 standard alone, so
#: the nonexistent `§1985:XI.4.4.4 GR99` passed this audit as it passed `cite.py --check`. RESOLVE hands
#: every edition-form citation of the population to `cite.resolve`, the one checker, with the quotation the citation is paired
#: with when there is one (`audit_doc_citations.citations`, the one reader of that pairing), and reports every part it
#: refuses: the rule list, the ordinal, the sub-item, the format, the table, a quotation under the wrong rule. A locator
#: that names nothing is PHANTOM's finding and a quotation misfiled to another clause the doc audit's MISFILED, so
#: RESOLVE does not repeat either; a quotation found nowhere (a paraphrase, a label: the doc audit's ungated `absent`)
#: leaves the citation's structure to be checked alone.
#:
#: ⛔ THE BASELINE IS DEBT, AND IT MAY ONLY SHRINK. The repository holds citations RESOLVE
#: refuses. They are listed, each by file, line, citation and failure kind, in
#: RESOLVE_BASELINE; `--check` allows exactly those and is RED on a failing citation the baseline does not list and on a
#: listed one that fails no more (repair it, then delete its entry: `--write-baseline` rewrites the file and refuses
#: to ADD an entry). An entry is matched on its file, citation and kind (as a multiset), not its line: an edit above a
#: listed citation moves it without making it new.
#: THE REGISTRY SHAPE (DESIGN-landing-pipeline.md section 5.4): one file per source file,
#: `<RESOLVE_BASELINE>/<the source's repository path>.json`, a JSON list of that source's entries (line, citation, kind,
#: reason), with no count beside them: two landings that touch different sources touch different files, and a count two
#: branches both lower is a value plain git merges wrongly. A source with no entry has no file. An entry's source is the
#: path of the file that holds it, never a key of its own (BASELINE_KEYS, `baseline_entries`).
RESOLVE_BASELINE = REPO / "scripts" / "spec" / "data" / "cite-resolve-baseline"
#: The keys a baseline entry may carry (`write_baseline` writes all four). No `file`: an entry naming a source of its own
#: would move its toleration to that source in a commit whose identities the settlers read as unchanged.
BASELINE_KEYS = frozenset({"line", "citation", "kind", "reason"})
#: The DEVLOG entries the sweep reads besides the gate's population (history, never gated: an entry is a record).
SWEEP_DEVLOG_DAYS = 31


@dataclasses.dataclass(frozen=True)
class Resolved:
    """One citation RESOLVE refused: where, what, why, and the designator the checker found the text under."""
    file: str
    line: int
    citation: str
    kind: str
    message: str
    suggestion: str | None
    edition: int

    def key(self) -> tuple[str, str, str]:
        return self.file, self.citation, self.kind


def context_of(lines: list[str], at: int) -> str:
    """The line before `lines[at]` that `resolve_line` reads as its context: the sentence a wrapped line continues. A table
    row is its own unit, so the row above it is no context: a row that names a wrong citation does not excuse the next
    row's (sorting a register moved a row under such a neighbour and its refused citation left the count)."""
    return "" if at == 0 or lines[at].startswith("|") else lines[at - 1]


def resolve_line(line: str, prev: str = "", form: bool = True) -> list[tuple[citation.Citation, "cite_mod.Verdict"]]:
    """(citation, refusing verdict) for every edition-form citation on ONE line that `cite.resolve` refuses, and, with
    `form`, every one a designator in no canonical form follows (`designator-not-canonical`)."""
    import audit_doc_citations  # noqa: PLC0415  (the quotation pairing's one reader; it imports this module's peers)
    quoted = {}
    for col, paired, quote, shape in audit_doc_citations.citations(line):
        quoted[paired.start] = (quote, col, shape)
    out = []
    if NAMED_AS_WRONG.search(line) or NAMED_AS_WRONG.search(prev):
        return out                                   # the line REPORTS a wrong citation (`_reported`'s first arm)
    for c in citation.scan(line):
        if c.error or c.bare or _repair_record(line, c):
            continue                                 # ⛔ not `_reported`: its quoted-spelling arm is PHANTOM's; a
            #                                          citation in backticks or quotes is the commonest form in docs/
            #                                          and kb/Work, and inheriting it would leave them unchecked
        if form and (loose := citation.loose_designator(line, c)) is not None:
            canonical = canonical_of(loose)
            out.append((c, cite_mod.Verdict(
                "designator-not-canonical",
                f"{loose.written!r}: the designator after {citation.render(c)} is in no form the citation parser reads, "
                "so it is unread; " + (f"write {canonical}" if canonical else
                                       "write SR n, GR n, AR n or RV n, the one `cite.py --check` with the quotation names"),
                canonical)))
        quote, col, pairing = quoted.get(c.start, (None, 0, ""))
        if pairing == "prefix" and audit_doc_citations.names_another_rule(line[c.end:col]):
            quote = None                             # the quote is the rule the prose names next, not this one's
        v = _resolved(c.edition, c.locator, c.rule, quote)
        if v.kind == "text-not-found" or (v.kind == "text-not-in-clause"
                                          and len(c.locator.split(".")) >= audit_doc_citations.FLOOR_SEGMENTS):
            v = _resolved(c.edition, c.locator, c.rule, None)
        if not v.ok and v.kind != "no-clause":
            out.append((c, v))
        for member in citation.chain(line, c):       # `GR6/GR99`: every designator of the chain, structure only
            m = _resolved(member.edition, member.locator, member.rule, None)
            if not m.ok and m.kind != "no-clause":
                out.append((member, m))
    return out


def canonical_of(loose: "citation.Loose") -> str | None:
    """The canonical citation a non-canonical designator spells, when it has exactly one: a spaced sub-item path glued
    to its rule (`GR3 c) 2)` -> `GR3c.2`), a rule named by number made the designator the catalog gives it (`rule 20`,
    `20)` -> `GR20`), else None (a list item, a prose clause, an ordinal two kinds share, a list of designators:`n    `a) b)`, `37) 39)`, `a)/c)`)."""
    c = loose.cited
    if loose.listed:
        return None
    if loose.ordinal is None:
        return loose.glued(c.rule) if c.rule else None
    if loose.item:
        # A list item (`item (3) c`): the designator of the one printed item with that number and sub-item,
        # its path already glued.
        designator = _item_designator(c.edition, c.locator, loose.ordinal, loose.path)
        return render_designated(c, designator) if designator else None
    designator = _designator_of(c.edition, c.locator, loose.ordinal)
    return loose.glued(designator) if designator else None


def render_designated(c: "citation.Citation", designator: str) -> str:
    return citation.render(citation.Citation(c.edition, c.locator, designator))


@functools.lru_cache(maxsize=None)
def _item_designator(edition: int, locator: str, n: int, path: tuple[str, ...]) -> str | None:
    if citation.transcription(edition) is None:
        return None
    return cite_mod.item_designator(edition, locator, n, path)


@functools.lru_cache(maxsize=None)
def _designator_of(edition: int, locator: str, ordinal: int) -> str | None:
    if citation.transcription(edition) is None:
        return None
    return cite_mod.designator_of(edition, locator, ordinal)


@functools.lru_cache(maxsize=None)
def _resolved(edition: int, locator: str, rule: str | None, quote: str | None):
    """`cite.resolve`, once per distinct (citation, quotation): the population repeats them by the thousand."""
    return cite_mod.resolve(citation.Citation(edition, locator, rule), quote)


def resolve_scan(paths) -> list[Resolved]:
    """RESOLVE over `paths`: every citation the one checker refuses, in file order."""
    out: list[Resolved] = []
    for path in paths:
        try:
            lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            continue
        if _opted_out(lines):
            continue
        rel = path.relative_to(REPO).as_posix()
        for i, line in enumerate(lines, 1):
            if "§" not in line or citation.example(line):
                continue
            for c, v in resolve_line(line, context_of(lines, i - 1), form=not rel.startswith(REGISTER_HISTORY)):
                out.append(Resolved(rel, i, citation.render(c), v.kind, v.message, v.suggestion, c.edition))
    return out


def resolve_population() -> list[pathlib.Path]:
    """The gate's RESOLVE population: every file PHANTOM reads, and the inventory's store records. Not the baseline: it
    RECORDS the failing citations, and read as a citer it would list each of its own entries again at every rewrite."""
    return [p for p in dict.fromkeys(citation_corpus.all_files() + citation_corpus.tooling_files()
                                     + citation_corpus.inventory_files()) if not p.is_relative_to(RESOLVE_BASELINE)]


def baseline_file(source: str, path: pathlib.Path = RESOLVE_BASELINE) -> pathlib.Path:
    """The baseline file of one source file (its repository path, `/`-separated)."""
    return path.joinpath(*source.split("/")).with_name(source.rsplit("/", 1)[-1] + ".json")


def baseline_entries(doc: object) -> list[dict]:
    """THE READER OF ONE BASELINE FILE (parsed JSON): its entries as `write_baseline` writes them. ValueError for any
    other shape: a document that is no list of objects, or an entry carrying a key BASELINE_KEYS does not hold (a
    `file` of its own among them). The settlers read an entry's identity through it (settle.citation_entries)."""
    if not isinstance(doc, list) or not all(isinstance(e, dict) for e in doc):
        raise ValueError("not a JSON list of entries")
    for e in doc:
        if extra := sorted(set(e) - BASELINE_KEYS):
            raise ValueError(f"an entry carries {', '.join(extra)}, which no baseline entry has (its keys: "
                             f"{', '.join(sorted(BASELINE_KEYS))}; its source is the file that holds it): {e}")
    return doc


def read_baseline(path: pathlib.Path = RESOLVE_BASELINE) -> list[dict]:
    """Every entry of the baseline, each with `file` its source, which the path of the baseline file holding it names
    and nothing in the entry overrides (`baseline_entries` refuses an entry of another shape: ValueError naming the
    file), in path order then line order."""
    if not path.is_dir():
        return []
    out: list[dict] = []
    for f in sorted(path.rglob("*.json")):
        source = f.relative_to(path).as_posix()[:-len(".json")]
        try:
            entries = baseline_entries(json.loads(f.read_text(encoding="utf-8")))
        except ValueError as e:
            raise ValueError(f"{f.relative_to(path).as_posix()} in {path}: {e}") from None
        out += [{**e, "file": source} for e in entries]
    return out


def baseline_drift(found: list[Resolved], baseline: list[dict]) -> tuple[list[Resolved], list[dict]]:
    """(failing citations the baseline does not list, listed entries that fail no more), matched as a multiset on
    (file, citation, kind)."""
    from collections import Counter  # noqa: PLC0415
    allowed = Counter((e["file"], e["citation"], e["kind"]) for e in baseline)
    new = []
    for r in found:
        if allowed[r.key()] > 0:
            allowed[r.key()] -= 1
        else:
            new.append(r)
    stale = []
    left = +allowed
    for e in baseline:
        k = (e["file"], e["citation"], e["kind"])
        if left[k] > 0:
            stale.append(e)
            left[k] -= 1
    return new, stale


def write_baseline(found: list[Resolved], path: pathlib.Path = RESOLVE_BASELINE, grow: bool = False,
                   reasons: dict[tuple[str, int, str], str] | None = None) -> int:
    """Rewrite the baseline from `found`. ⛔ It refuses to ADD an entry (the baseline may only shrink) unless `grow`
    (`--grow`), which only a change that makes the checker stricter uses, naming the growth in its kb/Work note.
    Each entry says WHY it stands: a designator in no canonical form the reason the
    canonicalizer leaves it (`reasons`, `citation_rewrite.reasons`), any other failure the checker's own message."""
    new, _stale = baseline_drift(found, read_baseline(path))
    if new and path.is_dir() and not grow:
        print(f"⛔ REFUSED: {len(new)} failing citation(s) the baseline does not list; repair them (the baseline may "
              f"only shrink). First: {new[0].file}:{new[0].line} {new[0].citation} [{new[0].kind}]")
        return 1
    by_source: dict[str, list[dict]] = {}
    for r in sorted(found, key=lambda r: (r.file, r.line, r.citation, r.kind)):
        by_source.setdefault(r.file, []).append(
            {"line": r.line, "citation": r.citation, "kind": r.kind, "reason": _reason(r, reasons or {})})
    path.mkdir(parents=True, exist_ok=True)
    written = 0
    for source, entries in by_source.items():
        f = baseline_file(source, path)
        text = json.dumps(entries, indent=1, ensure_ascii=False) + "\n"
        if not f.is_file() or f.read_text(encoding="utf-8") != text:   # an unchanged source's file is not rewritten
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_text(text, encoding="utf-8", newline="\n")
            written += 1
    keep = {baseline_file(src, path) for src in by_source}
    gone = [f for f in path.rglob("*.json") if f not in keep]
    for f in gone:
        f.unlink()
    for d in sorted((d for d in path.rglob("*") if d.is_dir()), key=lambda d: len(d.parts), reverse=True):
        if not any(d.iterdir()):
            d.rmdir()
    total = sum(map(len, by_source.values()))
    print(f"wrote {path.relative_to(REPO).as_posix() if path.is_relative_to(REPO) else path}: {total} "
          f"entr{'y' if total == 1 else 'ies'} in {len(by_source)} source file(s); {written} file(s) rewritten, "
          f"{len(gone)} removed")
    return 0


#: The reason of a non-canonical designator the canonicalizer would rewrite: it is debt only until the next run.
NOT_YET_REWRITTEN = "it has one canonical form: run --canonicalize over its file"
#: The reason of a non-canonical designator in a work register note's body or another file the canonicalizer never
#: rewrites: its owner's history (CLAUDE.md rule 8).
NEVER_REWRITTEN = "a file the canonicalizer never rewrites (the work register's history, the DEVLOG, a generated file)"


def _reason(r: Resolved, reasons: dict[tuple[str, int, str], str]) -> str:
    if r.kind != "designator-not-canonical":
        return r.message
    if (why := reasons.get((r.file, r.line, r.citation))) is not None:
        return why
    import citation_rewrite  # noqa: PLC0415  (it imports this module)
    return NEVER_REWRITTEN if citation_rewrite.never_rewritten(r.file) else NOT_YET_REWRITTEN


def devlog_recent(days: int = SWEEP_DEVLOG_DAYS) -> list[pathlib.Path]:
    """The DEVLOG entries committed within `days` (by their last commit's date): the sweep reads them, the gate does not."""
    import subprocess  # noqa: PLC0415
    out = subprocess.run(["git", "-C", str(REPO), "log", f"--since={days} days ago", "--name-only", "--format=",
                          "--", "DEVLOG/"], capture_output=True, text=True, check=True).stdout
    return sorted({REPO / p for p in out.split() if p.endswith(".md") and (REPO / p).is_file()})


def sweep(out_path: pathlib.Path) -> int:
    """Every failing citation of the gate's population and the last month's DEVLOG entries, to `out_path` as JSON,
    with the counts by edition, failure kind and top-level directory printed."""
    from collections import Counter  # noqa: PLC0415
    found = resolve_scan(resolve_population() + devlog_recent())
    rows = [dataclasses.asdict(r) for r in found]
    by = {name: Counter(key(r) for r in rows) for name, key in (
        ("edition", lambda r: str(r["edition"])), ("kind", lambda r: r["kind"]),
        ("directory", lambda r: r["file"].split("/")[0]))}
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps({"total": len(rows), "counts": {k: dict(v.most_common()) for k, v in by.items()},
                                    "failures": rows}, indent=1, ensure_ascii=False) + "\n", encoding="utf-8",
                        newline="\n")
    print(f"{len(rows)} failing citation(s) -> {out_path}")
    for name, counts in by.items():
        print(f"  by {name}: " + ", ".join(f"{k} {n}" for k, n in counts.most_common()))
    return 0


def resolve_findings(found: list[Resolved], baseline: list[dict] | None = None) -> list[tuple[str, str, str, str]]:
    """RESOLVE's gate findings: a refused citation the baseline does not list, and a listed one that fails no more."""
    new, stale = baseline_drift(found, read_baseline() if baseline is None else baseline)
    out = [("RESOLVE", f"{r.file}:{r.line}", r.citation, f"[{r.kind}] {r.message}"
            + (f" (the right citation: {r.suggestion})" if r.suggestion else "")) for r in new]
    out += [("RESOLVE-STALE", f"{e['file']}:{e['line']}", e["citation"],
             f"[{e['kind']}] listed in {RESOLVE_BASELINE.relative_to(REPO).as_posix()} but no longer fails: delete its "
             "entry (--write-baseline)") for e in stale]
    return out

def resolve_self_test() -> bool:
    """RESOLVE fires on each part of a citation, in every edition, and stays silent on the repaired twin;
    the baseline allows what it lists, refuses what it does not, and refuses an entry that fails no more."""
    cases = [
        ("no-ordinal", "the SORT statement (§1985:XI.4.4.4 GR99)"),  # citation-audit: example
        (None, "the SORT statement (§1985:XI.4.4.4 GR7)"),
        ("text-not-in-rule", 'it reads "input procedure may consist of any procedure needed to select, modify, or '
                             'copy" (§1985:XI.4.4.4 GR10)'),  # citation-audit: example
        (None, 'it reads "input procedure may consist of any procedure needed to select, modify, or copy" '
               '(§1985:XI.4.4.4 GR7)'),
        ("no-sub-item", "the three phases (§1985:XI.4.4.4 GR6d)"),  # citation-audit: example
        # the legs of the retired ordinal arms: RULE, FORMAT, SUBITEM and QUOTE-RULE, each with its twin
        ("no-ordinal", '    + "(ISO §2023:14.9.12.2 / §2023:14.9.12.3 SR6)");'),  # citation-audit: example
        (None, '    + "(§2023:14.9.12.2 / §2002:14.8.12.2 SR6)");'),
        ("no-format", "/// PERFORM VARYING (ISO §2023:14.9.28 Format 4): nested induction loops"),  # citation-audit: example
        (None, "/// PERFORM VARYING (ISO §2023:14.9.28 Format 2): nested induction loops"),
        ("no-sub-item", "/// serial SEARCH with VARYING (ISO §2023:14.9.37.4 GR8b) falls through"),  # citation-audit: example
        ("designator-not-canonical", "/// serial SEARCH with VARYING (ISO §2023:14.9.37.4 GR3 c) 2) falls through"),  # citation-audit: example
        # the English ARTICLE after a rule number is no sub-item
        (None, "/// ISO basis — §2023:14.9.37.4 GR8 (a serial SEARCH with VARYING falls through)"),
        ("text-not-in-rule", '/// An UNSIGNED receiver stores "the absolute value of the sending value" (ISO §2023:14.9.25.4 GR8) '  # citation-audit: example
                             'mod 2^bits.'),
        (None, '/// An UNSIGNED receiver stores "the absolute value of the sending value" (ISO §2023:14.9.25.4 GR6) '
               'mod 2^bits.'),
        # a sub-item path written spaced is unread, so it is refused as no canonical form; glued, it is
        # read and checked to its depth
        ("designator-not-canonical",
         '// An UNSIGNED item holds the magnitude (§2023:14.9.25.4 GR6 d) 2. b.) — "the absolute value").'),  # citation-audit: example
        (None, '// An UNSIGNED item holds the magnitude (§2023:14.9.25.4 GR6d.2.b) — "the absolute value").'),
        # a rule or a list item named in words or by its bare label is unread
        ("designator-not-canonical", "// the receiver (§2023:14.9.25.4 rule 6) is stored"),  # citation-audit: example
        ("designator-not-canonical", "// the receiver (§2023:14.9.25.4 6)) is stored"),  # citation-audit: example
        ("designator-not-canonical", "// an unlimited capacity (§2023:8.5.1.9.1 item (2))"),  # citation-audit: example
        # a list item: read as a designator, the item a rule holds is that rule's, an appendix's
        # list item is checked against the printed list (a quotation of it: cite.py's self-test, the pairing floor
        # being three locator segments)
        ("item-is-a-rule", "// the composite (§1985:VI.6.4.4 item 2) of operands"),  # citation-audit: example
        (None, "// the composite (§1985:VI.6.4.4 SR2) of operands"),
        (None, "// I-O status 9x (§1985:C.2 item 48) is the implementor's"),
        ("no-item", "// I-O status 9x (§1985:C.2 item 99)"),  # citation-audit: example
        ("designator-not-canonical", "// status 24 (§1985:VIII.1.3.4 item (3) c)) is set"),  # citation-audit: example
        ("designator-not-canonical", "the SORT statement (§1985:XI.4.4.4 rule 7) is read"),  # citation-audit: example
        # the abbreviation `r<n>` and a number glued after a letter are unread too
        ("designator-not-canonical", "PROHIBITED is EC-SIZE-TRUNCATION (§2023:11.9.11.2 r3d)"),  # citation-audit: example
        ("designator-not-canonical", "class S is not O (ISO §2023:14.9.39.3 SR12a2.)"),  # citation-audit: example
        (None, "class S is not O (ISO §2023:14.9.39.3 SR12a.2)"),
        # a rule chain (`GR6/GR99`) is every designator of it, not only the first (`citation.chain`)
        ("no-ordinal", "// the receiver rules (§2023:14.9.25.4 GR6/GR99) apply"),  # citation-audit: example
        ("no-ordinal", "// the receiver rules (§2023:14.9.25.4 GR6, GR8 and GR99) apply"),  # citation-audit: example
        (None, "// the receiver rules (§2023:14.9.25.4 GR6/GR7, GR8 and GR9) apply"),
        (None, "// the SET receiver (§2023:14.9.39.3 SR17 / GR3) is stored"),
        # a banner, two chains in reach of one quotation, a chain that opens the next sentence, a quotation filed under
        # another clause cited just before it and a draft's rule numbers say nothing of the standard (QUOTE-RULE's calibrations)
        (None, '/// the group: §2023:14.9.49.4 GR4 ("FORMATS 1 AND 2") selects it from the source element that contains the'),
        (None, '// §2023:14.9.39.4 GR29 — "does not evaluate to a NONNEGATIVE integer". GR30\'s minimum-capacity clamp'),
        (None, '// INTEGER 0 (§2023:8.8.1.1 "the figurative constant ZERO"; §2023:8.3.3.6.4 GR4 — the zero format is the value 0'),
        ("no-rule-list", "the SORT statement (§1985:XI.4.4.3 GR1)"),  # citation-audit: example
        ("no-ordinal", "COMPUTE (§2023:14.9.8.4 GR99)"),  # citation-audit: example
        ("no-rule-list", "COMPUTE (§2023:14.9.8 GR1)"),  # citation-audit: example
        (None, "COMPUTE (§2023:14.9.8.4 GR1b)"),
        ("no-ordinal", "INSPECT (§2002:14.8.21.3 GR99)"),  # citation-audit: example
        ("text-not-in-rule", '"integer-1 is the leftmost column of the printable item" '
                             '(§2014:13.18.14.3 GR6c)'),  # citation-audit: example
        (None, '"integer-1 is the leftmost column of the printable item" (§2014:13.18.14.3 GR6b)'),
        (None, "a phantom is PHANTOM's, not RESOLVE's (§1985:VII.5.3.2 GR3)"),
        ("no-ordinal", "the SORT statement (`§1985:XI.4.4.4 GR99`)"),  # citation-audit: example
        ("no-ordinal", 'the SORT statement ("§1985:XI.4.4.4 GR99")'),  # citation-audit: example
        (None, "the SORT statement (`§1985:XI.4.4.4 GR7`)"),
        (None, "the repair `§1985:XI.4.4.4 GR99` → `§1985:XI.4.4.4 GR7`"),  # citation-audit: example
        # a citation that closes its own sentence is not read against the next quotation
        (None, '"File-name-1 must be a sequentially organized file" (§1985:VII.2.12.3 SR1), and END OF REEL/UNIT "may '
               'only be used if file-name-2 is a sequentially organized file" (SR2)'),
        # nor against a quotation the prose gives to the next rule it names
        (None, '§1985:VI.6.19.4 GR3 puts the figurative constant in category alphanumeric and GR4 b moves it "as if the '
               'sending operand were described as an unsigned numeric integer"'),
    ]
    ok = True
    for want, line in cases:
        got = {v.kind for _c, v in resolve_line(line)}
        good = got == ({want} if want else set())
        print(f"  {'ok  ' if good else 'FAIL'} RESOLVE {'fires ' + want if want else 'silent'} on {line[:70]}"
              + ("" if good else f"  (got {sorted(got)})"))
        ok &= good
    import tempfile  # noqa: PLC0415
    with tempfile.TemporaryDirectory() as d:
        probe = pathlib.Path(d) / "baseline"
        a = Resolved("docs/x.md", 3, "§1985:XI.4.4.4 GR99", "no-ordinal", "", None, 1985)  # citation-audit: example
        b = Resolved("docs/x.md", 9, "§2023:14.9.8 GR1", "no-rule-list", "", None, 2023)  # citation-audit: example
        quiet = write_baseline([a, b], probe, grow=True) == 0
        moved = baseline_drift([dataclasses.replace(a, line=40), b], read_baseline(probe)) == ([], [])
        new = baseline_drift([a, b, dataclasses.replace(b, file="docs/y.md")], read_baseline(probe))[0]
        stale = baseline_drift([a], read_baseline(probe))[1]
        refused = write_baseline([a, b, dataclasses.replace(b, file="docs/y.md")], probe) == 1
        shrinks = write_baseline([a], probe) == 0 and len(read_baseline(probe)) == 1
        per_source = (baseline_file("docs/x.md", probe).is_file() and not (probe / "docs" / "y.md.json").exists()
                      and json.loads(baseline_file("docs/x.md", probe).read_text(encoding="utf-8"))
                      == [{"line": 3, "citation": a.citation, "kind": a.kind, "reason": a.message}])
        held = baseline_file("docs/x.md", probe)
        kept = held.read_text(encoding="utf-8")
        held.write_text(json.dumps([{**json.loads(kept)[0], "file": "docs/y.md"}]), encoding="utf-8", newline="\n")
        try:
            moved_away = read_baseline(probe)
        except ValueError as e:
            moved_away = str(e)
        held.write_text(kept, encoding="utf-8", newline="\n")
        foreign = (isinstance(moved_away, str) and "docs/x.md.json" in moved_away and "an entry carries file" in moved_away
                   and baseline_entries(json.loads(kept)) == json.loads(kept))
        emptied = write_baseline([], probe) == 0 and not list(probe.rglob("*.json")) and not (probe / "docs").exists()
    print(f"  {'ok  ' if foreign else 'FAIL'} the baseline reader refuses an entry carrying a key no entry has (a `file` "
          "naming another source): an entry's source is the file that holds it"
          + ("" if foreign else f" (read: {moved_away})"))
    ok &= foreign
    history = not resolve_line("the receiver (§2023:14.9.25.4 rule 6) is stored", form=False)  # citation-audit: example
    print(f"  {'ok  ' if history else 'FAIL'} a work-register note's body is not read for the designator form")
    ok &= history
    rows = ["| a | names a wrong citation: phantom |", "| b | §2023:14.9.8 GR1 |", "a phantom sentence", "wrapped here"]
    context = [context_of(rows, i) for i in range(4)] == ["", "", "| b | §2023:14.9.8 GR1 |", "a phantom sentence"]
    print(f"  {'ok  ' if context else 'FAIL'} a wrapped line reads the line above as its context, and a table row reads none")
    ok &= context
    base = (quiet and moved and len(new) == 1 and [e["citation"] for e in stale] == [b.citation]
            and refused and shrinks and per_source and emptied)
    print(f"  {'ok  ' if base else 'FAIL'} the baseline allows its entries wherever their line moves, is RED on a new "
          "failure and on an entry that no longer fails, and refuses to grow; it is one file per source with no count, "
          "and a source with no entry has no file (kb/Work PB7083)")
    return ok and base


# ── THE ORDINAL FAMILY ───────────────────────────────────────────────────────────────────

#: `§2023:14.9.39 Format 7`, `ISO 14.9.39 format 6`, `14.9.39.2 Formats 11`. The clause may be the CONSTRUCT
#: (§2023:14.9.39) or its general-format subclause (§2023:14.9.39.2) — this repository writes both, so both are keyed.
#: A clause number of ANOTHER edition's citation (`§2002:14.9.39 Format 4`) is not read (`NOT_ANOTHER_EDITION`).
FORMAT_CITE = re.compile(r"(?<![\d.])" + citation.NOT_ANOTHER_EDITION + r"(\d+(?:\.\d+){1,4})\s+Formats?\s+(\d+)", re.I)

#: A rule designator: `GR4`, `SR16`. ⛔ AN ORDINAL HAS AT MOST THREE DIGITS — no clause prints a thousand rules, and
#: `(.3 SR 18556, .4 GR 18567)` in a scout table is a pair of LINE NUMBERS that an unbounded `\d+` read as rules 18556 and
#: 18567. (The sub-item the old ordinal arms read after the number is `cite.resolve`'s.)
RULE_CITE = re.compile(r"\b(GR|SR)\s?(\d{1,3})(?!\d)")

#: An ISO-shaped clause number, with or without the `§` — `(ISO 14.9.39 Format 10 GR18)` is how half the
#: goldens write it. Three segments minimum, so a doc's own bare `§4.2` is not read as a citation; the clause number of
#: ANOTHER edition's citation (`§2002:14.8.4`) is not a 2023 token (`citation.NOT_ANOTHER_EDITION`).
CLAUSE_TOKEN = re.compile(r"(?<![\d.])" + citation.NOT_ANOTHER_EDITION + r"(\d+(?:\.\d+){2,4})(?![\d.])")

#: ⛔ INSIDE A MESSAGE STRING A TWO-SEGMENT CLAUSE IS A CITATION WHEN IT CARRIES THE `§` — `(ISO §2023:11.7 SR6)`, (citation-audit: example)
#: `(ISO §2023:13.16 SR16 …)`. The three-segment floor exists for PROSE (a doc's own bare `§4.2`), and it made the (citation-audit: example)
#: diagnostic family blind to exactly the unqualified citations it exists to catch: fourteen shipped in
#: `OoClassTable`/`DataBinder` messages while DIAG-UNQUALIFIED read zero. The `§` is
#: the evidence; a bare `11.7` in a message is still not read. The mark is the 2023 one (`§2023:11.7`; a bare `§11.7`
#: is no citation, and BARE refuses it).
DIAG_CLAUSE_TOKEN = re.compile(r"(?<![\d.])" + citation.NOT_ANOTHER_EDITION
                               + r"(?:" + citation.MARK_2023 + r"(\d+\.\d+)|(\d+(?:\.\d+){2,4}))(?![\d.])")

#: How far to the LEFT a rule designator may look for the clause it belongs to. A line cites one clause and
#: then several of its rules (`§2023:14.9.37.4 GR4/GR6/GR9`, `§2023:14.9.39 Format 9 SR21 / §2023:8.4.3.13`), so the carry is
#: necessary; bounding it stops a clause named at the head of a long prose line from claiming a rule at its end.
CARRY = 60

#: How close a `Format n` must sit to a rule designator to be read as CITING it (`§2023:14.9.39 Format 10 GR18`).
ADJACENT = 12

#: A file that spells wrong ordinals ON PURPOSE declares itself, exactly as it does for the phantom and
#: misfiling checks. Both markers are honoured here because a note about INHERITED CITATIONS tabulates wrong
#: clause/quote pairings and wrong clause/ordinal pairings in the same table — one register, one opt-out.
ORDINAL_MARKERS = (MARKER, "audit-doc-citations: names-misfilings")

#: The checks that are SOUND but arrive with a backlog larger than the change that adds them. Such a check
#: reports on every run and gates under `--check-all` until its sweep closes; see the note in `main`.
#: ⛔ A CHECK LEAVES THIS SET THE DAY ITS BACKLOG REACHES ZERO, IN THE SAME CHANGE — that is what keeps a
#: burned-down arm from regrowing while the others are still being swept. DIAG-UNQUALIFIED, RULE and SUBITEM
#: are not in it. The set is EMPTY: every check gates in every file the corpus scans — including the ones no
#: scope prefix named (`CLAUDE.md`), which is why the per-scope tuple went with the backlog rather than being
#: widened. A new check that lands with a backlog enters here, by name, with its owner in kb/Work.
MEASURED_BACKLOG: frozenset[str] = frozenset()


def _gates(finding) -> bool:
    return finding[0] not in MEASURED_BACKLOG

#: A C# string literal — where a citation stops being a note to a reader and becomes text a USER is shown.
#: Verbatim (`@"…"`) and raw (`"""…"""`) literals are not matched and do not need to be: a diagnostic message
#: is an ordinary or interpolated literal in every site measured, and a missed literal costs a finding the
#: audit would have made, never a false one.
CS_STRING = re.compile(r'"(?:[^"\\\n]|\\.)*"')

#: A rule KIND written with NO ordinal — `(ISO §2023:14.9.18 SR)`, `(ISO §2023:11.8 SR)`. It names no rule at all, so a
#: reader sent to look it up has a clause and a promise. Four exclusions, each MEASURED on the first run:
#:  · `{` — `SR{rule}` and `SR{arm.SyntaxRule}` are INTERPOLATIONS whose ordinal is computed at run time.
#:  · `-` — `SR-14.9.28.3-2` is a traceability-inventory ROW ID, not a citation.
#:  · a following digit or letter is `SR1`/`SRs`, which `RULE_CITE` and the prose own.
#:  · ⛔ `(?!\s*\d)` — THE SPACE. `§2023:14.9.23.3 SR 10` and `§2023:13.5.3 SR 1` are ordinals written with a space, and
#:    they were the arm's only two findings after the five real ones were repaired: both CORRECT citations,
#:    accused because the separator was a space rather than nothing. Reading the arm's own output is what
#:    caught it (`feedback_measure_the_selectors_complement` — and a finding is a claim about a line, so the
#:    two shapes had to be told apart before the arm could gate).
BARE_KIND = re.compile(r"(?<![A-Za-z0-9-])(GR|SR)(?![A-Za-z0-9{-])(?!\s*\d)")

_HEADING = re.compile(r"^#{2,6}\s+([0-9]+(?:\.[0-9]+)*|[A-Z](?:\.[0-9]+)+)\s*(.*)$")
#: A `Format n (name):` banner line of a `.2` General format(s) subclause. ⚠ THE COLON IS OPTIONAL AFTER A
#: PARENTHESIZED NAME THAT ENDS THE LINE: the transcription of §2023:8.4.3.1.2 prints `Format 8
#: (predefined-address)` and `Format 9 (address-identifier)` with no colon, so the audit read §2023:8.4.3.1.2 as
#: having no Format 9 and accused every correct citation of identifier Format 9 — the address-identifier.
#: A bare `Format n` with neither a name nor a colon is still not a banner (it is prose).
_FORMAT_LINE = re.compile(r"^\s*Format\s+(\d+)\s*(?:\(([^)]*)\)\s*(?::|$)|:)")
_RULE_LINE = re.compile(r"^\s*(\d+)\\\)\s")
#: The standard PARTITIONS a rule block by general format, in its own words, on a line of its own: `ALL
#: FORMATS`, `FORMAT 1`, `FORMATS 1 AND 2`. That partition is what makes FORMAT-RULE exact.
_BANNER = re.compile(r"^\s*(ALL FORMATS|FORMATS?(?:\s+\d+)(?:\s*(?:,|AND)\s*\d+)*)\s*$")


#: The subclause each rule KIND lives in, by the standard's own uniform layout (`.1` General · `.2` General
#: formats · `.3` Syntax rules · `.4` General rules).
_RULE_HOME = {"SR": ".3", "GR": ".4"}


def catalog_rule_tops() -> dict[tuple[str, str], int]:
    """`(clause, kind) -> the highest rule ordinal that block has`, from the COMMITTED rule catalog — so DIAG-UNQUALIFIED
    runs with no submodule, like SUBJECT and HEADER. Each block is keyed under the clause the catalog files it under
    (`§2023:14.9.39.4`), never under its statement's clause as well: a citation that omits the subclause is
    DIAG-UNQUALIFIED's finding, and `cite.resolve` refuses it.

    ⛔ THE CATALOG IS THE AUTHORITY ON WHAT A RULE IS, and this audit does not get a second opinion. The
    standard's transcription numbers rules `1\\)` in some blocks and `1.` in others, and the SUB-items of a
    rule are numbered `1.` `2.` in exactly the same shape at exactly the same indent — a second parser written
    here read a sub-item as a rule. `extract_rule_catalog.py` settled that ambiguity once (`place()`, the
    sublist machinery); one mechanism, one place."""
    tops: dict[tuple[str, str], int] = {}
    for r in CATALOG_2023.rules():
        if r["sublist"] != 1:
            continue
        k = (r["section"], r["kind"])
        tops[k] = max(tops.get(k, 0), r["ordinal"])
    return tops


def spec_ordinals():
    """What only the STANDARD ITSELF carries; None when the private submodule is absent.

    Returns `(formats, owner)`:
      · `formats[clause] = {n: name}`   — the general formats a construct prints, read from the `Format n
                                          (name):` lines of its `.2` subclause and keyed under both spellings
                                          (`cite.resolve` reads a `Format n` under either, too).
      · `owner[(clause, kind)] = {n: {formats} | None}` — the FORMAT partition each rule sits under, from the
                                          standard's own banners (`ALL FORMATS`, `FORMAT 1`, `FORMATS 1 AND 2`),
                                          keyed under the clause the catalog files the block under.
                                          None where the block carries no banner before that rule.
    """
    if not SPEC.exists():
        return None
    text = SPEC.read_text(encoding="utf-8")
    heads: list[tuple[int, str, str]] = []
    banners: list[tuple[int, set[int] | None]] = []
    formats: dict[str, dict[int, str | None]] = {}
    pos, in_formats, clause = 0, False, None
    for line in text.splitlines(keepends=True):
        stripped = line.rstrip("\r\n")
        if (h := _HEADING.match(stripped)) is not None:
            clause, title = h.group(1), h.group(2)
            heads.append((pos, clause, title))
            in_formats = GENERAL_FORMAT_TITLE.search(title.strip()) is not None
        elif in_formats and clause and (f := _FORMAT_LINE.match(stripped)) is not None:
            for key in (clause, clause.rsplit(".", 1)[0]):
                formats.setdefault(key, {}).setdefault(int(f.group(1)), f.group(2))
        elif (b := _BANNER.match(stripped)) is not None:
            banners.append((pos, None if b.group(1).upper().startswith("ALL")
                            else {int(n) for n in re.findall(r"\d+", b.group(1))}))
        pos += len(line)
    segment = {cl: (start, heads[i + 1][0] if i + 1 < len(heads) else len(text))
               for i, (start, cl, _t) in enumerate(heads)}

    by_block: dict[tuple[str, str], list[tuple[int, str]]] = {}
    for r in CATALOG_2023.rules():
        if r["sublist"] == 1 and r["section"] in segment:
            by_block.setdefault((r["section"], r["kind"]), []).append((r["ordinal"], r["text"]))

    owner: dict[tuple[str, str], dict[int, set[int] | None]] = {}
    for (cl, kind), items in by_block.items():
        lo, hi = segment[cl]
        seg = text[lo:hi]
        # ⛔ LOCATE THE RULES IN ORDER, EACH AFTER THE LAST. Searching the whole segment per rule matched the
        # FIRST text that looked like the rule's opening, and sibling rules open alike — §2023:8.8.4.4.4 GR3 ("If
        # the data item referenced by identifier-1 …") landed on GR1's sentence, so GR3's "span" was GR1's and
        # every one of its a)–n) sub-items read as absent. Rules are printed in ordinal order; the cursor is
        # what says so.
        located: list[tuple[int, int]] = []
        cursor = 0
        for ordinal, body in sorted(items):
            words = body.split()[:6]
            if not words:
                continue
            probe = re.compile(r"\s+".join(re.escape(w) for w in words))
            if (m := probe.search(seg, cursor)) is not None:
                located.append((m.start(), ordinal))
                cursor = m.end()
        for start, ordinal in located:
            part = [f for p, f in banners if lo <= p < lo + start]
            owner.setdefault((cl, kind), {})[ordinal] = part[-1] if part else None
    return formats, owner


def _block_owner(owner: dict, clause: str, kind: str) -> dict[int, set[int] | None]:
    """The FORMAT partition of the rule block `clause` names: the block filed under `clause` itself or, when `clause` is
    the STATEMENT's (`§2023:14.9.39 Format 10 GR18`, the form a general-format citation takes), its own subclause for
    the kind (`.3` syntax rules, `.4` general rules). A lookup, never an alias: the block stays filed under one clause."""
    return owner.get((clause, kind)) or owner.get((clause + _RULE_HOME[kind], kind)) or {}


def _name_hits(text: str, name: str) -> list[int]:
    """WHERE the line spells this format's OWN name — `data-pointer assignment` for
    `data-pointer-assignment`, hyphen or space. POSITIONS, not a yes/no, because a line may carry more than
    one format citation and a name belongs to the citation it stands NEXT TO (`_owning_cite`).

    ⚠ THREE-PART NAMES ONLY, and the threshold was measured. A one-word name (`all`, `serial`, `inline`,
    `attribute`, `validation`) is ordinary English; a TWO-word one is ordinary COBOL vocabulary
    (`condition-name`, `report-writer`, `index-assignment`) and appears in text that is about something else
    entirely — at two the check reported four correct citations, every one of them a line that merely used the
    words. At three (`data-pointer-assignment`, `object-reference-assignment`, `dynamic-capacity-table`) the
    name is specific enough that writing it is a statement about WHICH FORMAT, which is the claim this check
    is checking."""
    parts = name.split("-")
    if len(parts) < 3:
        return []
    pat = r"\b" + r"[ -]".join(re.escape(p) for p in parts) + r"\b"
    return [m.start() for m in re.finditer(pat, text, re.I)]


def _owning_cite(cites: list[tuple[int, int]], pos: int) -> int:
    """⛔ A FORMAT NAME BELONGS TO THE CITATION IT STANDS NEXT TO, NOT TO EVERY CITATION ON ITS LINE.
    Returns the index of the nearest citation span (ties to the earlier one).

    Measured on landing train 36: `§2023:8.4.2.2.2 Format 1 … §2023:8.4.3.1 Format 10, qualified-linage-counter`
    (conformance-suite/cases/8.4.3.14-LINAGE-COUNTER/pb489-linage-operand-is-linage-counter.cob:11) is CORRECT on both halves — the
    two clauses genuinely print the SAME format name under DIFFERENT numbers — and the whole-line test
    attributed the second citation's name to the first and accused it. No name-uniqueness assumption can
    stand in for this; the POSITION is the only thing that separates the two claims."""
    return min(range(len(cites)),
               key=lambda j: (0 if cites[j][0] <= pos < cites[j][1]
                              else min(abs(pos - cites[j][0]), abs(pos - cites[j][1])), j))


def _rule_citations(line: str):
    """Every rule designator on the line, paired with the clause it is filed under. Yields `(match, clause)`
    left to right; the attribution itself is `_clause_left_of`, which the diagnostic-string family also uses —
    one answer to "which clause does this designator belong to" (`feedback_one_rule_one_place`)."""
    for m in RULE_CITE.finditer(line):
        if (clause := _clause_left_of(line, m.start())) is not None:
            yield m, clause


def _ordinal_findings(rel: str, lines: list[str], data):
    """The two checks of the ordinal family that `cite.resolve` does not make: a general format NAMED in words beside a
    different ordinal (FORMAT-NAME), and a rule printed under a format other than the one the line cites (FORMAT-RULE).
    The rest of the family (a rule or format number the clause does not have, a sub-item it does not have, a quotation
    under another rule) is `cite.resolve`'s, through RESOLVE."""
    formats, owner = data if data is not None else ({}, {})
    out: list[tuple[str, str, str, str]] = []
    for i, line in enumerate(lines, 1):
        site = f"{rel}:{i}"
        # ⛔ AND A WRONG ORDINAL THAT IS BEING REPORTED AS ONE IS NOT A DEFECT — the same rule PHANTOM lives
        # by, and the same regex. A `kb/Work` note that says "the site cites Format 4 for a data-pointer SET,
        # but data-pointer assignment is Format 7" is the REPAIR RECORD; flagging it would make the audit red
        # on its own fix and teach the next author to delete the forensics.
        if NAMED_AS_WRONG.search(line):
            continue
        cited_formats: list[tuple[int, str, int]] = []
        # Every format citation on the line, in order — the anchors `_owning_cite` measures a spelled format
        # NAME against. Collected BEFORE the loop so each name can be weighed against all of them.
        cite_spans = [(c.start(), c.end()) for c in FORMAT_CITE.finditer(line)]
        for j, m in enumerate(FORMAT_CITE.finditer(line)):
            clause, n = m.group(1), int(m.group(2))
            if (d := formats.get(clause)) is None or n not in d:
                continue                       # a format the clause does not print is RESOLVE's (`no-format`)
            cited_formats.append((m.end(), clause, n))
            named = {k for k, v in d.items()
                     if v and any(_owning_cite(cite_spans, q) == j for q in _name_hits(line, v))}
            if named and n not in named:
                k = sorted(named)[0]
                out.append(("FORMAT-NAME", site, clause,
                            f"§2023:{clause} Format {n} is {d[n]}, but this line names Format {k} ({d[k]})"))
        for m, clause in _rule_citations(line):
            kind, num = m.group(1), int(m.group(2))
            part = _block_owner(owner, clause, kind).get(num, "absent")
            if part in (None, "absent"):
                continue                       # ALL FORMATS, or a block the standard does not partition
            # ⛔ ONE PAIRING PER CITATION, AND IT HAS TO BE ADJACENT. Pairing every format on the line with
            # every rule on it is a CROSS PRODUCT, and a line that legitimately discusses several
            # (`DIAGNOSTICS.md`'s generated rows, a kb table of format→rule) then produced a dozen findings
            # about a sentence that claimed nothing. A PAIRED citation is written `§2023:14.9.39 Format 10 GR18` —
            # the rule follows its format immediately — so only the format that ENDS within ADJACENT
            # characters of the rule is read as making a claim about it.
            near = [(c, n) for end, c, n in cited_formats if 0 <= m.start() - end <= ADJACENT]
            if len(near) != 1:
                continue
            fclause, fnum = near[0]
            if fclause.split(".")[:3] == clause.split(".")[:3] and fnum not in part:
                out.append(("FORMAT-RULE", site, clause,
                            f"§2023:{clause} {kind}{num} is printed under FORMAT {'/'.join(map(str, sorted(part)))}"
                            f", not under the Format {fnum} this line cites"))
    return out


def _diagnostic_findings(rel: str, lines: list[str], direct: dict[tuple[str, str], int]):
    """⛔ THE DIAGNOSTIC-STRING FAMILY. A citation inside a C# string literal is read ALONE, by
    a user, in a terminal — there is no derivation beside it and no reader who can supply the missing level.
    Such a citation "must resolve to a clause the citation checker can address — i.e. it
    must carry the subclause, and the rule number it names must exist in that subclause".

    Two arms, and the population is what separates them:

      DIAG-NO-RULE       — a rule KIND with no ordinal (`(ISO §2023:14.9.18 SR)`). It names no rule AT ALL, so it
                           cannot be wrong and cannot be right; `cite.py` has nothing to resolve. Five sites in
                           message strings, against 2683 tree-wide in prose (`§2023:13.5.3 SR 1`, `SR-14.9.28.3-2`,
                           "the 1561-1563 SR band"), which is why the scope IS the string literal.
      DIAG-UNQUALIFIED   — the clause carries no rule block of that kind DIRECTLY, while a child subclause does:
                           `§2023:14.9.39 SR17`, where the syntax rules are §2023:14.9.39.3. The ordinal checks resolve (citation-audit: example)
                           it for prose, where a block's clause may be written both ways, and a message
                           the user is sent to look up must carry the subclause. It gates under `--check`.

    ⚠ THE RANGE CHECK IS DELIBERATELY NOT REPEATED HERE. RESOLVE (`cite.resolve`) runs over every line of every
    file, message strings included, and refuses an ordinal or a sub-item the clause does not have. A second
    implementation of the same question would be a second place for one rule to live."""
    out: list[tuple[str, str, str, str]] = []
    for i, line in enumerate(lines, 1):
        if NAMED_AS_WRONG.search(line):
            continue
        for sm in CS_STRING.finditer(line):
            s = sm.group(0)
            if "§" not in s:
                continue
            site = f"{rel}:{i}"
            for m in BARE_KIND.finditer(s):
                if (clause := _clause_left_of(s, m.start(), DIAG_CLAUSE_TOKEN)) is None:
                    continue
                kinds = sorted(k for k in (clause, *_children_with(direct, clause, m.group(1)))
                               if (k, m.group(1)) in direct)
                where = f" — that block is §2023:{kinds[0]}" if kinds else ""
                out.append(("DIAG-NO-RULE", site, clause,
                            f"§2023:{clause} {m.group(1)} names no rule: a message a user reads carries the clause "
                            f"and no ordinal{where}"))
            for m in RULE_CITE.finditer(s):
                kind = m.group(1)
                if (clause := _clause_left_of(s, m.start(), DIAG_CLAUSE_TOKEN)) is None:
                    continue
                if (clause, kind) in direct:
                    continue                   # the citation carries the subclause its rules live in
                kids = _children_with(direct, clause, kind)
                if not kids:
                    continue                   # not a block the catalog knows under this clause at all
                out.append(("DIAG-UNQUALIFIED", site, clause,
                            f"§2023:{clause} has no {kind} block of its own — {kind}{m.group(2)} is in "
                            f"§2023:{kids[0]}, and a message string is read without the context that supplies it"))
    return out


def _opted_out(lines: list[str]) -> bool:
    """A file that spells wrong ordinals ON PURPOSE declares itself in its first 40 lines. One test, both
    scans — two copies of a SUPPRESSION is how a file ends up exempt from one arm and not its sibling."""
    return any(mk in "\n".join(lines[:40]) for mk in ORDINAL_MARKERS)


def _clause_left_of(text: str, pos: int, token: re.Pattern = CLAUSE_TOKEN) -> str | None:
    """The ISO-shaped clause number nearest to the LEFT of `pos`, within `CARRY` — the same attribution the
    ordinal arm makes, restricted to one string literal so it cannot cross into the code around it. The
    diagnostic family passes `DIAG_CLAUSE_TOKEN`, which also reads a `§`-marked two-segment clause."""
    best, best_end = None, -1
    for c in token.finditer(text, 0, pos):
        if pos - c.end() <= CARRY:
            best, best_end = next(g for g in c.groups() if g), c.end()
    # ⛔ A CITATION OF ANOTHER EDITION BETWEEN THEM OWNS THE DESIGNATOR: in `§2023:14.9.8 … §2002:14.8.4
    # SR2` the SR2 is 2002's, and filing it under 14.9.8 would measure it against the wrong standard's rules.
    if best is not None and any(c.edition != 2023 and c.end > best_end for c in citation.scan(text[:pos])):
        return None
    return best


def _children_with(direct: dict[tuple[str, str], int], clause: str, kind: str) -> list[str]:
    """The subclauses of `clause` that DO carry a rule block of this kind, nearest level first."""
    return sorted(c for (c, k) in direct if k == kind and c.startswith(clause + "."))


def diagnostic_scan(direct=None):
    """The diagnostic-string family over the compiler's own C#. Needs only the COMMITTED rule catalog, so it
    runs with the spec submodule absent — like SUBJECT and HEADER, and unlike the ordinal family."""
    findings: list[tuple[str, str, str, str]] = []
    if not direct:
        return findings
    for path in citation_corpus.code_files():
        try:
            lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            continue
        if _opted_out(lines):
            continue
        findings += _diagnostic_findings(path.relative_to(REPO).as_posix(), lines, direct)
    return findings


def ordinal_scan(data):
    """The ordinal family over EVERY line of every citation-bearing file — message strings included, which is
    the half the comment-block checks structurally cannot reach."""
    findings: list[tuple[str, str, str, str]] = []
    if data is None:
        return findings
    for path in citation_corpus.all_files():
        try:
            lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            continue
        if _opted_out(lines):
            continue
        findings += _ordinal_findings(path.relative_to(REPO).as_posix(), lines, data)
    return findings



#: ⛔ CONSTRUCT-CODE: what a construct citation may not NAME. Each entry is a kind of token that is
#: the implementation, never the standard's rule. They are shapes, not a list of members, so the next member a refactor
#: moves is refused without an edit here. `GnuCOBOL` and `WiseOwl` are product names, not identifiers.
CONSTRUCT_CODE = (
    ("a C# member", re.compile(r"\b[A-Z][A-Za-z0-9]*\.[A-Za-z_]\w*")),
    ("a source file", re.compile(r"\b[\w-]+\.(?:cs|g4|json|md|txt|ps1|py)\b")),
    ("a call", re.compile(r"\w\(\)")),
    ("a generated name", re.compile(r"__[A-Z]")),
    ("a PascalCase identifier", re.compile(r"\b[A-Z][a-z0-9]+(?:[A-Z][A-Za-z0-9]*)+\b")),
    ("a camelCase identifier", re.compile(r"\b[a-z]+[A-Z]\w*")),
    ("a SCREAMING_SNAKE identifier", re.compile(r"\b[A-Z]+_[A-Z_]+\b")),
    ("a generic type", re.compile(r"\w<\w+>")),
    ("a leading-underscore identifier", re.compile(r"(?<!\w)_[a-z]")),
)
CONSTRUCT_PRODUCT_WORDS = frozenset({"GnuCOBOL", "WiseOwl"})

#: What a construct citation may not SAY about the project: where the construct is gated, how far it is built, which
#: wave or decision made it so. That is the DEVLOG's and the work register's, and it goes stale in a message.
CONSTRUCT_HISTORY = (
    ("an implementation-status word", re.compile(r"\bLIVE\b")),
    ("a DEVLOG / register pointer", re.compile(r"\bDEVLOG\b|kb/Work|\bPB\d+")),
    ("a phase / wave / step marker", re.compile(r"\bPhase\b|\bPHASE-\d+|\bwave\b|\bStep\b|\bP1\d\b|\bM2-|\bUDF-\d|\bW[123](?:\.\d)?\b")),
    ("an emit-site or gate pointer", re.compile(r"emit site|\bgate\b|\bgated\b|-gated")),
    ("a decision or review id", re.compile(r"\bD\d+\b|\bD-[A-Z]\d|\bR\d+\b")),
    ("a line pointer into the spec", re.compile(r"@\d{3,}|\s:\d{3,}")),
    ("a version-change-reference pointer", re.compile(r"\bVCR\b")),
    ("a diagnostic code", re.compile(r"\bCOBOL\d{4}\b")),
    ("a register remark", re.compile(r"\bmodeled at\b|\bcompanion of\b|\bpinned\b|\binterval encoding\b|dual-obligation")),
    ("a change-list marker", re.compile(r"\b(?:REMOVED|CHANGED)\b")),
    ("a transcription note", re.compile(r"\bfolio\b|\brendered\b|\btranscription\b")),
)


def construct_citation_defects(text: str) -> list[str]:
    """Why `text` is not a rule citation: each token naming code or project history, with the kind it is.
    The ONE implementation, shared by the audit and the self-test."""
    out: list[str] = []
    for label, rx in CONSTRUCT_CODE:
        for m in rx.finditer(text):
            if m.group(0) not in CONSTRUCT_PRODUCT_WORDS:
                out.append(f"{label} `{m.group(0)}`")
    for label, rx in CONSTRUCT_HISTORY:
        for m in rx.finditer(text):
            out.append(f"{label} `{m.group(0)}`")
    return out


def construct_citation_scan(root: pathlib.Path = REPO):
    """CONSTRUCT-CODE over every citation `ConstructRegistry` and `CompilerDirectiveCatalog` put in front of a user:
    a row's `citation` (and its `citation2002` / `citation2014`) and `rule1985`, and the `citation` of its directive blocks. The catalogue is one file per construct
    (construct_store, kb/Work PB5110), so a finding is sited at the row's own file."""
    findings: list[tuple[str, str, str, str]] = []
    try:
        rows = construct_store.read_rows(root)
    except (OSError, SystemExit) as e:
        return [("CONSTRUCT-CODE", construct_store.STORE_REL, "", f"the construct catalogue cannot be read: {e}")]
    for row in rows:
        rel = f"{construct_store.STORE_REL}/{construct_store.row_name(row['id'])}"
        at = next((n for n, ln in enumerate((root / rel).read_text(encoding="utf-8").splitlines(), 1)
                   if re.match(r'\s*"id":\s*"', ln)), 1)
        blocks_ = [(k, row.get(k)) for k in ("citation", "citation2002", "citation2014", "rule1985")] + [
            (f"{k}.citation", (row.get(k) or {}).get("citation")) for k in ("directiveOperand", "directivePlacement")]
        for key, text in blocks_:
            if not text:
                continue
            for defect in construct_citation_defects(text):
                findings.append(("CONSTRUCT-CODE", f"{rel}:{at}", row["id"],
                                 f"row {row['id']} {key} names {defect}; a construct citation names the standard's rule "
                                 f"only (kb/Work PB4467), because ConstructRegistry copies it into the diagnostic"))
    return findings


def agreement_scan(calls: list | None = None) -> list[tuple[str, str, str, str]]:
    calls = edition_cite_sites.read_calls(REPO) if calls is None else calls
    return edition_cite_sites.findings(calls, edition_cite_sites.generated_chains(REPO),
                                       edition_cite_sites.read_exceptions())


def agreement_summary(calls: list) -> str:
    computed = sum(not c.compared for c in calls)
    return (f"AGREEMENT: {len(calls) - computed} of {len(calls)} Cite-family calls compared, {computed} with a computed slot "
            "not compared")


def agreement_main() -> int:
    calls = edition_cite_sites.read_calls(REPO)
    findings = agreement_scan(calls)
    print(agreement_summary(calls))
    print(f"⛔ {len(findings)} finding(s)\n" if findings else "No finding gates.\n")
    for kind, site, _cited, msg in findings:
        print(f"  [{kind}] {site}\n      {msg}")
    return 1 if findings else 0


def audit(subjects: dict[str, str], own: dict[str, str], universe: set[str] | None, ordinals=None,
          direct=None, calls=None):
    findings: list[tuple[str, str, str, str]] = (phantom_scan(universe) + ordinal_scan(ordinals)
                                                 + diagnostic_scan(direct) + construct_citation_scan()
                                                 + resolve_findings(resolve_scan(resolve_population()))
                                                 + agreement_scan(calls))
    for path in citation_corpus.declaration_files():
        rel = path.relative_to(REPO).as_posix()
        for lineno, parts, context, window, label, head in blocks(path):
            cited = [c for p in parts for c in cited_2023(p)]
            if not cited:
                continue
            site = f"{rel}:{lineno}"
            for kind, cite_, msg in _checks(parts, context, window, subjects, own, universe,
                                            label=label, head=head):
                findings.append((kind, site, cite_, msg))
    return findings


SELF_TEST = [
    # (kind that must fire, the comment block, the declaration line under it, the file suffix)
    ("SUBJECT", "// ROUNDED [MODE IS rounding-mode] (§2023:14.9.4, COBOL-2002). The MODE phrase selects one of the\n"
                "// eight ISO rounding modes; bare ROUNDED defaults to NEAREST-AWAY-FROM-ZERO.",
     "roundedPhrase", ".g4"),
    ("HEADER", "// LINAGE clause (ISO §2023:13.16) — page-based printing for sequential files", "linageClause",
     ".g4"),
    ("PHANTOM", "// A figurative constant operand (ISO §2023:8.3.1.2).", "figurative", ".g4"),
    # ⛔ THE GOLDEN LEG. Narrowing SUBJECT/HEADER to a `.cob` header's LABEL line can only be trusted if
    # the narrowed check is still SEEN to fire on the defect it exists for: a golden whose OPENING
    # citation names the wrong construct (feedback_measure_the_selectors_complement — a selector is
    # evidence about what it returned, never about what it dropped).
    ("SUBJECT", "      *>--- conformance-case\n      *> id: x\n      *> rules: [GR-13.18.34.4-1]\n"
     "      *>    accept: [2023]\n      *>---\n"
                "      *> ISO §2023:14.9.4 — the ROUNDED MODE phrase on this ADD.",
     "       ADD 1 TO WS-A ROUNDED MODE IS TRUNCATION.", ".cob"),
    # ⛔ AND THE HEADER LEG BEHIND THE METADATA BLOCK. Skipping the suite metadata when looking for
    # the comment's head is a WIDENING — without it, HEADER matches `--- conformance-case`, finds no
    # capitalised construct name, and is silently disabled on every suite test (as the corpus's
    # `reject-at:` line was). A widening that has never been seen to fire is not a widening.
    ("HEADER", "      *>--- conformance-case\n      *> id: x\n      *> rules: [GR-13.18.34.4-1]\n"
     "      *>    accept: [2023]\n      *>---\n"
               "      *> LINAGE clause (ISO §2023:13.16) — page-based printing for sequential files",
     "       DISPLAY \"X\".", ".cob"),
]
SELF_TEST_CLEAN = [
    ("// ROUNDED [MODE IS rounding-mode] (§2023:14.7.4, COBOL-2002). The MODE phrase selects one of the\n"
     "// eight ISO rounding modes; bare ROUNDED defaults to NEAREST-AWAY-FROM-ZERO.", "roundedPhrase",
     ".g4"),
    ("// LINAGE clause (ISO §2023:13.18.34) — page-based printing for sequential files", "linageClause", ".g4"),
    ("// A figurative constant operand (ISO §2023:8.3.3.6).", "figurative", ".g4"),
    # the repaired twin of the golden leg — AND the false positive the narrowing exists to stop: the
    # label is right and a LATER line cites a DIFFERENT construct's clause on purpose, to contrast.
    ("      *>--- conformance-case\n      *> id: x\n      *> rules: [GR-13.18.34.4-1]\n"
     "      *>    accept: [2023]\n      *>---\n"
     "      *> ISO §2023:14.7.4 — the ROUNDED MODE phrase on this ADD.\n"
     "      *> Unlike §2023:13.18.34, the LINAGE clause, which has no rounding of any kind.",
     "       ADD 1 TO WS-A ROUNDED MODE IS TRUNCATION.", ".cob"),
    ("      *>--- conformance-case\n      *> id: x\n      *> rules: [GR-13.18.34.4-1]\n"
     "      *>    accept: [2023]\n      *>---\n"
     "      *> LINAGE clause (ISO §2023:13.18.34) — page-based printing for sequential files",
     "       DISPLAY \"X\".", ".cob"),
]


#: ⛔ THE ORDINAL LEGS. Each pair is (kind that must fire, the DEFECT line, its REPAIRED twin) and both halves
#: go through the real `_ordinal_findings`. Every defect here is one this audit is written against, taken from
#: the tree, not invented. The legs of the checks RESOLVE makes (a rule or format number, a sub-item, a
#: quotation under another rule) are in `resolve_self_test`.
ORDINAL_SELF_TEST = [
    ("FORMAT-NAME",
     "/// <summary>SET data-pointer assignment (§2023:14.9.39 Format 4; Phase-4b increment 1)",
     "/// <summary>SET data-pointer assignment (§2023:14.9.39 Format 7; Phase-4b increment 1)"),
    # ⛔ THE SILENT TWIN IS A LINE WITH TWO CITATIONS, and it is the one this check accused (landing
    # train 36, conformance-suite/cases/8.4.3.14-LINAGE-COUNTER/pb489-linage-operand-is-linage-counter.cob:11). §2023:8.4.2.2.2 Format 7
    # and §2023:8.4.3.1 Format 10 are BOTH named `qualified-linage-counter`, so a whole-line name test cannot tell
    # which citation the name belongs to; `_owning_cite` gives it to the one it stands next to. The DEFECT
    # half is the same name beside the WRONG number with no second citation to own it.
    ("FORMAT-NAME",
     "/// The LINAGE clause operand (§2023:13.18.34) is §2023:8.4.2.2.2 Format 1, qualified-linage-counter.",
     "*> a qualified-data-name (§2023:8.4.2.2.2 Format 1), while LINAGE-COUNTER is an IDENTIFIER "
     "— §2023:8.4.3.1 Format 10, qualified-linage-counter."),
    # The pairing check: rule 12 is printed under the standard's own `FORMAT 7` banner, and the statement's clause
    # (`§2023:14.9.39`, not its `.4`) is the form a paired citation takes.
    ("FORMAT-RULE",
     "// SET pointer TO NULL (ISO §2023:14.9.39 Format 4, GR12 — the address is stored)",
     "// SET pointer TO NULL (ISO §2023:14.9.39 Format 7, GR12 — the address is stored)"),
]


#: ⛔ THE DIAGNOSTIC-STRING LEGS, each pair (kind that must fire, the DEFECT line, its REPAIRED twin). Every
#: defect is a message string taken from `src/`, verbatim.
DIAG_SELF_TEST = [
    # `§2023:14.9.18.3` has no rule about RETURNING at all — the rule this loud stage rests on is a GENERAL one,
    # §2023:14.9.18.4 GR2 — so the repair changes the KIND as well as the level.
    ("DIAG-NO-RULE",
     'w.Line(LoudStmt("GOBACK RETURNING without a PROCEDURE DIVISION RETURNING item (ISO §2023:14.9.18 SR)"));',
     'w.Line(LoudStmt("GOBACK RETURNING without a PROCEDURE DIVISION RETURNING item (ISO §2023:14.9.18.4 GR2)"));'),
    ("DIAG-UNQUALIFIED",
     '    edition.Error("COBOL0867", $"{where}: SET receiver (ISO §2023:14.9.39 SR17)");',  # citation-audit: example
     '    edition.Error("COBOL0867", $"{where}: SET receiver (ISO §2023:14.9.39.3 SR17)");'),
    # ⛔ AND THE TWO-SEGMENT CLAUSE: `§2023:11.7` is below the prose floor of three
    # segments, and fourteen OO messages hid there while this arm read zero.
    ("DIAG-UNQUALIFIED",
     '    + "one USING and no RETURNING (ISO §2023:11.7 SR7)");',  # citation-audit: example
     '    + "one USING and no RETURNING (ISO §2023:11.7.3 SR7)");'),
    # ⛔ THE THREE SHAPES THAT MUST STAY SILENT, and each was a candidate the measurement rejected:
    # an INTERPOLATED ordinal is computed at run time and is a citation the reader never sees unqualified;
    # a row id is not a citation; and the same bare kind in a COMMENT is prose, where the repository's
    # two-spellings convention holds and 2683 sites would otherwise be accused.
    (None,
     '    Edition.Error(code, $"{w}: (ISO §2023:12.3.7.3 SR{rule})");   // and the row SR-12.3.7.3-4',
     '    Edition.Error(code, $"{w}: (ISO §2023:12.3.7.3 SR{rule})");'),
    (None,
     '    // the SET receiver rule (ISO §2023:14.9.39 SR17) and its GR — see §2023:14.9.39.4 GR',  # citation-audit: example
     '    // the SET receiver rule (ISO §2023:14.9.39.3 SR17)'),
    # ⛔ AND THE ORDINAL WRITTEN WITH A SPACE — `SR 10`, not `SR10`. Both of the arm's remaining findings on
    # its first full run were this shape (`OoBinder.cs:645`, `ConstructRegistry.g.cs:119`, generated from
    # the construct catalogue) and both citations were CORRECT. An ordinal separated by a space is an ordinal.
    (None,
     '    Err($"BY REFERENCE argument \'{a}\' references OBJECT data (ISO §2023:14.9.23.3 SR 10); pass it BY CONTENT");',
     '    Err($"BY REFERENCE argument \'{a}\' references OBJECT data (ISO §2023:14.9.23.3 SR 10)");'),
]


def diagnostic_self_test(direct) -> bool:
    ok = True
    for want, defect, repaired in DIAG_SELF_TEST:
        fires = {k for k, _s, _c, _m in _diagnostic_findings("probe.cs", [defect], direct)}
        quiet = {k for k, _s, _c, _m in _diagnostic_findings("probe.cs", [repaired], direct)}
        good = (want in fires if want else not fires) and not quiet
        ok &= good
        label = f"fires {want}" if want else "silent calibration"
        print(f"  {'ok  ' if good else 'FAIL'} {label:24s} on {defect.strip()[:52]}"
              + ("" if good else f"   (fired {sorted(fires)}, twin fired {sorted(quiet)})"))
    return ok


#: CONSTRUCT-CODE: (the kind that must fire, a citation as a row once carried it, its repaired twin). Each defect
#: is a citation the construct catalogue carried; each twin is what the row says now.
CONSTRUCT_SELF_TEST = [
    ("a C# member",
     "ISO 14.9.13.2 (range-expression); a COBOL-2002 addition; bind-site gate (DataBinder.TryResolveRangeAlphabet)",
     "ISO 14.9.13.2 (range-expression); a COBOL-2002 addition"),
    ("an emit-site or gate pointer",
     "ISO §2023:7.2.4.2 / §2023:7.2.4.4 GR4-GR7 — emit site: the frontend",
     "ISO §2023:7.2.4.2 / §2023:7.2.4.4 GR4-GR7"),
    ("a camelCase identifier",
     "ISO §2023:12.3.8 (OO); the repositoryEntry rule",
     "ISO §2023:12.3.8 (OO)"),
    ("a source file",
     "ISO 14.2.2 (RAISING phrase, introduced 2002); grammar CobolParserCore.g4:487",
     "ISO 14.2.2 (RAISING phrase, introduced 2002)"),
    ("a call",
     "ISO §2023:13.18.42; the dialect predicate is2002() gates it",
     "ISO §2023:13.18.42"),
    ("an implementation-status word",
     "ISO §2023:13.18.60.4 GR13 (USAGE clause; the implementor-defined float trio); LIVE",
     "ISO §2023:13.18.60.4 GR13 (USAGE clause; the implementor-defined float trio)"),
    ("a DEVLOG / register pointer",
     "§2023:8.9: a user-defined word at COBOL-85, reserved from COBOL-2002 (the EC family, DEVLOG 585 correction)",
     "§2023:8.9: a user-defined word at COBOL-85, reserved from COBOL-2002"),
    ("a line pointer into the spec",
     "an obsolete COBOL-85 element that ISO/IEC 1989:2002 deleted (§2023:8.9 @10459-10460)",
     "an obsolete COBOL-85 element that ISO/IEC 1989:2002 deleted (§2023:8.9)"),
    ("a line pointer into the spec",
     "obsolete 2014, removed 2023 (Annex E :49036)",
     "obsolete 2014, removed 2023 (Annex E)"),
    ("a version-change-reference pointer",
     "§2002:12.3.4.15; §2023:12.4.5.15.1; VCR row 7.39",
     "§2002:12.3.4.15; §2023:12.4.5.15.1"),
    ("a diagnostic code",
     "ISO §2023:13.18.60.4 GR16 (binary128); non-support COBOL1564",
     "ISO §2023:13.18.60.4 GR16 (binary128)"),
    ("a register remark",
     "the COBOL-85 debugging declarative; modeled at 85; companion of debugging-mode-removed-2002",
     "the COBOL-85 debugging declarative"),
    ("a change-list marker",
     "an obsolete COBOL-85 element (§1985:VI.6.7.2, REMOVED)",
     "an obsolete COBOL-85 element (§1985:VI.6.7.2)"),
    ("a transcription note",
     "ISO §2023:7.3.18.2 general format (rendered, folio 78)",
     "ISO §2023:7.3.18.2 general format"),
    ("a generated name",
     "ISO §2023:11.7.4 GR1a; the accessors are named __GET_P and __SET_P",
     "ISO §2023:11.7.4 GR1a"),
    ("a PascalCase identifier",
     "ISO §2023:15.94.3 AR1; the one BindNumvalCFamily bind",
     "ISO §2023:15.94.3 AR1"),
    ("a SCREAMING_SNAKE identifier",
     "ISO §2023:15.14 BYTE-LENGTH; pinned implementor widths, INTRINSICS_DESIGN",
     "ISO §2023:15.14 BYTE-LENGTH"),
    ("a generic type",
     "ISO §2023:13.18.38 Format 4; the CobolDynTable<T> substrate",
     "ISO §2023:13.18.38 Format 4"),
    ("a leading-underscore identifier",
     "ISO §2023:8.9; cobolWord and _dataNameTokens admit it",
     "ISO §2023:8.9"),
    ("a phase / wave / step marker",
     "ISO §2023:14.9.47; releases all record locks (Phase 4d)",
     "ISO §2023:14.9.47"),
    ("a decision or review id",
     "ISO §2023:15.51 LOCALE-COMPARE; D8 window 1502 below 2002",
     "ISO §2023:15.51 LOCALE-COMPARE"),
    (None,
     "GnuCOBOL 3.2 cobol2002.conf: obsolete 2002, removed 2014; Annex E.3.3 item 14; X3.23-1985 Format 2",
     "GnuCOBOL 3.2 cobol2002.conf: obsolete 2002, removed 2014; Annex E.3.3 item 14; X3.23-1985 Format 2"),
]


#: (line, the CONFORMANCE findings it must give) over a planted statement of sections {"3", "7"} and keys
#: {"D-SWK", "DOC-A.1-56"}: each misattribution of the standard's clauses to the statement, and the shapes the arm
#: passes.
CONFORMANCE_SELF_TEST = [
    ("the intermediate (docs/CONFORMANCE.md §4.2.16)", 1),  # citation-audit: example
    ("see CONFORMANCE.md#DOC-A.1-999 for the byte", 1),  # citation-audit: example
    ("see CONFORMANCE.md#7 for the register", 1),  # citation-audit: example
    ("docs/CONFORMANCE.md §3 D-SWK, and CONFORMANCE.md#DOC-A.1-56.", 0),
    ("the section ends a sentence: docs/CONFORMANCE.md §7.", 0),
    ("a template: docs/CONFORMANCE.md#DOC-A.1-<n> and #DRV-{rule-id}, CONFORMANCE.md#DRV-{rule-id}", 0),
    ("a planted bad anchor CONFORMANCE.md#DOC-A.1-999  // citation-audit: example", 0),
]


def conformance_self_test() -> bool:
    """CONFORMANCE fires on each misattribution and stays silent on a real section, a real key, a template and a marked
    example; a work-register note's body is not its population."""
    sections, keys = frozenset({"3", "7"}), frozenset({"D-SWK", "DOC-A.1-56"})
    ok = True
    for line, want in CONFORMANCE_SELF_TEST:
        got = len(conformance_findings("docs/probe.md", [line], sections, keys))
        print(f"  {'ok  ' if got == want else 'FAIL'} CONFORMANCE gives {want} on {line[:70]}"
              + ("" if got == want else f"  (got {got})"))
        ok &= got == want
    held = [f for at in REGISTER_HISTORY for f in conformance_findings(at + "PB1.md", [CONFORMANCE_SELF_TEST[0][0]], sections, keys)]
    print(f"  {'ok  ' if not held else 'FAIL'} CONFORMANCE reads no note or record of a register")
    return ok and not held


def construct_self_test() -> bool:
    ok = True
    for want, defect, repaired in CONSTRUCT_SELF_TEST:
        fires = {d.split(" `")[0] for d in construct_citation_defects(defect)}
        quiet = construct_citation_defects(repaired)
        good = (want in fires if want else not fires) and not quiet
        ok &= good
        label = f"fires {want}" if want else "silent calibration"
        print(f"  {'ok  ' if good else 'FAIL'} {label:34s} on {defect[:52]}"
              + ("" if good else f"   (fired {sorted(fires)}, repaired twin fired {quiet})"))
    return ok


def ordinal_self_test(ordinals) -> bool:
    if ordinals is None:
        print("  ⚠ THE ORDINAL CHECKS could not be self-tested — specs/ISO_COBOL_2023.md is absent")
        return True
    ok = True
    for want, defect, repaired in ORDINAL_SELF_TEST:
        fires = {k for k, _s, _c, _m in _ordinal_findings("probe", [defect], ordinals)}
        quiet = {k for k, _s, _c, _m in _ordinal_findings("probe", [repaired], ordinals)}
        good = (want in fires if want else not fires) and not quiet
        ok &= good
        label = f"fires {want}" if want else "silent calibration"
        print(f"  {'ok  ' if good else 'FAIL'} {label:24s} on {defect.strip()[:56]}"
              + ("" if good else f"   (fired {sorted(fires)}, repaired twin fired {sorted(quiet)})"))
    return ok


#: ⛔ THE EDITION-FORM LEGS: (the kind that must fire or None for silent, the line). A citation in
#: the edition form is validated against its own edition, the phantom of one edition is not hidden by another's
#: clause, and a document's own `§` stays out of every check.
EDITION_SELF_TEST = [
    ("PHANTOM", "a figurative constant operand (§2023:8.3.1.2)"),
    (None, "a figurative constant operand (§2023:8.3.3.6)"),
    ("PHANTOM", "the data description entry (§1985:VII.5.3.2)"),
    (None, "the data description entry (§1985:VI.5.3.4 GR3)"),
    ("CITATION", "the default is EC-ALL CHECKING OFF (§5000: the line it was on)"),  # citation-audit: example
    ("CITATION", "a Roman locator for an ISO edition (§2023:VI.5)"),  # citation-audit: example
    ("PHANTOM", "a clause the 2014 transcription lacks (§2014:99.99)"),
    (None, "a sort-merge file (§2014:14.9.23.2 SR2)"),
    (None, "the old comment cited §2023:8.3.1.2, which does not exist"),
    (None, "DESIGN-locale-facility §4.4.3 and plan §0"),
]


def edition_self_test(universe: set[str]) -> bool:
    ok = True
    for want, line in EDITION_SELF_TEST:
        got = {k for k, _c, _m in _phantoms(line, universe)}
        good = got == ({want} if want else set())
        print(f"  {'ok  ' if good else 'FAIL'} {'fires ' + want if want else 'silent'} on {line[:60]}"
              + ("" if good else f"  (got {sorted(got)})"))
        ok &= good
    # ⛔ AND THE BARE REFUSAL: a bare citation of a 2023 clause is BARE; a document's own section,
    # another edition's free-text number and a reported phantom are not.
    bare = [{k for k, _c, _m in _bares(line, universe, set(), "")} for line in (
        "the MOVE statement (§14.9.25.4 GR6)", "DESIGN-locale-facility §4.4.3", "COBOL-85 §5.3.2 GR3",  # citation-audit: example
        "the old comment cited §8.3.1.2")]  # citation-audit: example
    good = bare == [{"BARE"}, set(), set(), set()]
    print(f"  {'ok  ' if good else 'FAIL'} BARE fires on a bare 2023 citation, silent on a document's section, "
          "another edition's free text and a reported phantom" + ("" if good else f"  (got {bare})"))
    # A document's own headings, plain or with a section sign, are its sections; an edition-form heading is not.
    own = own_sections(["### 3.1 Shared state", "### §3.2 COPY expansion reuse", "## § 4.1 Execution",  # citation-audit: example
                        "### §2023:14.9.27.3 SR2 measured"])
    heads = own == {"3.1", "3.2", "4.1"}
    print(f"  {'ok  ' if heads else 'FAIL'} own_sections reads plain and §-signed headings, never an edition-form one"
          + ("" if heads else f"  (got {sorted(own)})"))
    # ⛔ THE TOOLING IS AUDITED, ITS STRING LITERALS INCLUDED: a script that prints a bare citation of
    # the standard is refused, the example marker is the one exemption, and the population reaches every tooling tree.
    planted = 'print(f"<h2>the ' + "§" + '4.2.16 documentation posture</h2>")'
    script = [kind for kind, *_ in file_findings("scripts/spec/planted.py", [planted], universe)]
    marked = file_findings("scripts/spec/planted.py", [f"{planted}  # {citation.EXAMPLE_MARKER}"], universe)
    reach = all(citation_corpus.tooling(p) for p in (
        "scripts/spec/gen_ledger.py", "tools/x/Program.cs", ".github/workflows/ci.yml", ".claude/skills/x/SKILL.md"))
    tooled = script == ["BARE"] and not marked and reach and not citation_corpus.tooling("scripts/x.png")
    print(f"  {'ok  ' if tooled else 'FAIL'} BARE fires on a bare 4.2.16 in a script's string literal, silent on its "
          "marked twin; the population reaches scripts/, tools/, .github/ and .claude/"
          + ("" if tooled else f"  (got {script}, marked {marked}, reach {reach})"))
    return ok and good and heads and tooled


def self_test(subjects, own, universe, ordinals=None, direct=None) -> int:
    """⛔ A GATE THAT HAS NEVER BEEN SEEN TO FAIL IS NOT EVIDENCE. Each check is fired on the exact defect it
    was written for, and then on its repaired twin, which must be silent."""
    import tempfile

    def kinds(comment: str, decl: str, suffix: str = ".g4") -> set[str]:
        with tempfile.TemporaryDirectory() as d:
            p = pathlib.Path(d) / ("probe" + suffix)
            p.write_text(comment + "\n" + decl + "\n", encoding="utf-8", newline="\n")
            _, parts, ctx, win, label, head = next(blocks(p))
            return {k for k, _c, _m in _checks(parts, ctx, win, subjects, own, universe, phantom=True,
                                              label=label, head=head)}

    ok = True
    for want, comment, decl, suffix in SELF_TEST:
        got = kinds(comment, decl, suffix)
        print(f"  {'ok  ' if want in got else 'FAIL'} fires {want:8s} on {comment.splitlines()[0][:66]}")
        ok &= want in got
    for comment, decl, suffix in SELF_TEST_CLEAN:
        got = kinds(comment, decl, suffix)
        print(f"  {'ok  ' if not got else 'FAIL'} silent on the REPAIRED {comment.splitlines()[0][:52]}"
              + (f"  (got {sorted(got)})" if got else ""))
        ok &= not got
    if universe is None:
        print("  ⚠ PHANTOM could not be self-tested — specs/ISO_COBOL_2023.md is absent")
    else:
        ok &= edition_self_test(universe)
    ok &= ordinal_self_test(ordinals)
    ok &= diagnostic_self_test(direct)
    ok &= construct_self_test()
    ok &= conformance_self_test()
    ok &= resolve_self_test()
    ok &= edition_cite_sites.self_test()
    print("SELF-TEST:", "PASS" if ok else "FAIL")
    return 0 if ok else 1


def _related(a: str, b: str) -> bool:
    """One clause is the other, or is under it — `§2023:14.9.25.4` answers a citation of `§2023:14.9.25`."""
    return a == b or a.startswith(b + ".") or b.startswith(a + ".")


def _checks(parts, context, window, subjects, own, universe, phantom=False, label=None, head=None):
    """The three checks over ONE comment block — the ONE implementation, shared by the audit and the self-test
    so a self-test cannot pass against a check the audit does not run. `phantom` is off in the audit, where
    PHANTOM runs once per LINE over the wider corpus (`phantom_scan`) and would otherwise double-report.

    `label` is the sub-block whose citations LABEL the construct and `head` is the line the comment OPENS
    with (see `blocks`); SUBJECT reads the first, HEADER the second, PHANTOM the whole block. Both default
    to the whole block, which is what every non-`.cob` file yields."""
    out: list[tuple[str, str, str]] = []
    if label is None:
        label = parts
    if head is None:
        head = parts
    cited = [c for p in label for c in cited_2023(p)]
    ctx_names = names_in(context)
    near = names_in(window)

    if phantom and universe is not None:
        for p in parts:
            for kind, c, msg in _phantoms(p, universe):
                out.append((kind, c, msg))

    for c in cited:
        subj = subjects.get(c)
        if not subj or (m := NAMED.match(subj)) is None:
            continue
        head = m.group(1).split()[0]
        if head in near:
            continue
        other = sorted(w for w in ctx_names if w in own and not _related(own[w], c))
        if other:
            out.append(("SUBJECT", c,
                        f"§2023:{c} is {subj}, and {head} is named nowhere near here; this comment is about "
                        + " / ".join(f"{w} (§2023:{own[w]})" for w in other[:3])))

    if head and (hm := HEADER.match(head[0].strip())):
        words = hm.group(1).split()
        # ⛔ A TWO-WORD HEADER WHOSE SECOND WORD IS STRUCTURAL IS NOT A ONE-WORD CONSTRUCT. "REPORT SECTION
        # rules (§2023:13.14 …)" is about the report section, not about the REPORT clause (§2023:13.18.46) — falling
        # back to the first word accused a correct citation. `DELETE RECORD` still falls back, because RECORD
        # there is the statement's own optional word, not a structural noun.
        cands = [hm.group(1)] if len(words) > 1 and words[1] in STRUCTURAL else [hm.group(1), words[0]]
        for cand in cands:
            if (t := own.get(cand)) is None:
                continue
            if not any(_related(c, t) for c in cited):
                out.append(("HEADER", ",".join(cited),
                            f"the header names {cand} (§2023:{t}) but cites " + ", ".join("§2023:" + c for c in cited)))
            break
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="exit 1 on any GATING finding (the gate)")
    ap.add_argument("--check-all", action="store_true",
                    help="exit 1 on EVERY finding, the measured backlog included — the gate kb/Work's "
                         "rule-ordinal sweep drives to zero, and what --check becomes the day it gets there")
    ap.add_argument("--self-test", action="store_true", help="prove every check fails on a real defect")
    ap.add_argument("--agreement", action="store_true",
                    help="run AGREEMENT alone (the Cite-family calls' edition slots); exit 1 on a finding")
    ap.add_argument("--sweep", metavar="JSON", type=pathlib.Path,
                    help="write every citation RESOLVE refuses (the gate's population and the last month's DEVLOG) "
                         "with its file, line, failure kind and suggestion, and print the counts")
    ap.add_argument("--write-baseline", action="store_true",
                    help="rewrite RESOLVE's baseline of known failures; refuses to add an entry")
    ap.add_argument("--grow", action="store_true",
                    help="with --write-baseline: let it ADD entries. Only for a change that makes the CHECKER stricter "
                         "(a rule catalog lands, a new arm), which names the growth and its count in its kb/Work note")
    ap.add_argument("--canonicalize", nargs="+", metavar="PREFIX",
                    help="rewrite in place every non-canonical designator with exactly one canonical form (RESOLVE's "
                         "designator-not-canonical) in the population's files under these path prefixes, and every "
                         "expectation that quotes a rewritten message with it (citation_rewrite.py, kb/Work PB6035)")
    ap.add_argument("--dry-run", action="store_true", help="with --canonicalize: plan and report, write nothing")
    ap.add_argument("--report", metavar="JSON", help="with --canonicalize: write what the run rewrote and left, and why")
    args = ap.parse_args()
    if args.agreement:
        return agreement_main()
    if args.sweep:
        return sweep(args.sweep)
    if args.canonicalize:
        import citation_rewrite  # noqa: PLC0415  (it imports this module: RESOLVE's population and its form refusal)
        return citation_rewrite.canonicalize(args.canonicalize, args.dry_run, args.report)
    if args.write_baseline:
        import citation_rewrite  # noqa: PLC0415  (it imports this module)
        return write_baseline(resolve_scan(resolve_population()), grow=args.grow, reasons=citation_rewrite.reasons())

    subjects = catalog_subjects()
    own = construct_clause(subjects)
    universe = spec_clauses()
    ordinals = spec_ordinals()
    direct = catalog_rule_tops()

    if args.self_test:
        return self_test(subjects, own, universe, ordinals, direct)

    if universe is None:
        # ⛔ REFUSE, NEVER SKIP. `specs/ISO_COBOL_2023.md` is TRACKED in this repository (only the PDF
        # lives in the private submodule), so its absence means a broken checkout — and this audit now gates CI
        # (`audits` job), where a skip of PHANTOM and the ordinal family would print a green over half the checks.
        print("⛔ specs/ISO_COBOL_2023.md is absent — it is tracked in this repository, so this checkout is broken. "
              "PHANTOM and the ordinal checks cannot run, and the audit refuses rather than report a partial green.")
        return 2

    calls = edition_cite_sites.read_calls(REPO)
    findings = audit(subjects, own, universe, ordinals, direct, calls)
    gating = [f for f in findings if _gates(f)]
    backlog = [f for f in findings if not _gates(f)]
    print(f"{len(citation_corpus.all_files())} files and {len(citation_corpus.tooling_files())} tooling files scanned for phantoms, {len(citation_corpus.declaration_files())} for construct agreement · {len(own)} constructs keyed to their own clause")
    print(f"RESOLVE: {len(citation_corpus.inventory_files())} inventory records read besides; "
          f"{len(read_baseline())} known failing citation(s) allowed by "
          f"{RESOLVE_BASELINE.relative_to(REPO).as_posix()} — DEBT, which may only shrink (kb/Work PB5317)")
    print(agreement_summary(calls))
    print(f"⛔ {len(gating)} finding(s)\n" if gating else "No finding gates.\n")
    for kind, site, cited, msg in gating:
        print(f"  [{kind}] {site}\n      {msg}")
    if backlog:
        # ⛔ NOT SILENT, AND NOT GREEN EITHER. A check that is SOUND can still arrive with a
        # backlog too large for the change that adds it (each site needs its own derivation from the standard).
        # Hiding them would be a green gate over a known defect (feedback_green_test_can_hold_a_gap_open);
        # failing on them would stop every other lane on a backlog none of those lanes wrote. So they PRINT, every run, with their count and
        # their owner, and `--check-all` is the gate whoever burns them down runs.
        tally = {k: sum(1 for f in backlog if f[0] == k) for k in sorted({f[0] for f in backlog})}
        print(f"\n⚠ {len(backlog)} MEASURED, NOT YET GATING "
              f"({' · '.join(f'{n} {k}' for k, n in tally.items())}) — "
              f"the checks in MEASURED_BACKLOG ({', '.join(sorted(MEASURED_BACKLOG))}) arrived with a backlog; "
              "each site needs its own derivation from the standard, the sweep is owned in kb/Work, and "
              "`--check-all` gates on them.")
        if args.check:
            # Under the per-commit gate this is a HEADLINE, not a wall: the count is the fact another lane
            # needs, and the list is one command away. Run without --check (or with --check-all) to see it.
            print("   (run `python scripts/spec/audit_code_citations.py` for the list)\n")
        else:
            print()
            for kind, site, cited, msg in backlog:
                print(f"  [{kind}] {site}\n      {msg}")
    if args.check_all:
        return 1 if findings else 0
    return 1 if (gating and args.check) else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
