"""docchecks/customer.py — what a customer reads names nothing that only a maintainer has.

The conformance statement as the packages carry it (`conformance_source.customer_text`), the customer's part of
`docs/conformance/README.md` and the user manual state facts about the compiler. A work note's number, a path in this
repository, a test's name or an account of earlier work tells a customer nothing, so each is a finding. In the statement's
sources such a reference stands in a `<!-- maintainers: ... -->` comment or in a `Pinned by` cell.
"""
from __future__ import annotations

import re
from pathlib import Path

from . import common, manual, reference
from .common import Check

import conformance_source  # noqa: E402

README = "docs/conformance/README.md"
MAINTAINERS_HEADING = "\n## For maintainers\n"

#: What is internal, and the words that say so in a finding. Each is a mark no sentence for a customer needs.
INTERNAL = (
    ("a work note", re.compile(r"\bkb/\w+|\bPB\d{2,5}\w?\b|\bVCR\b")),
    ("a repository path", re.compile(
        r"(?<![\w/.:-])(?:conformance-suite|scripts|specs|specs-private|src|tests)/[\w.@*-]+"
        r"|(?<![\w/.:-])docs/(?!CONFORMANCE\.md)[\w.@*-]+")),
    ("an internal document", re.compile(
        r"\bDESIGN(?:-[\w-]+|_\w+)?\.md\b|\bDESIGN-[a-zA-Z][\w-]+|\b\w+_DESIGN\b|\bCLAUDE\.md\b|\bPROMPT\.md\b|\bDEVLOG\b")),
    ("a test's name", re.compile(
        r"\b(?:conformance(?:-test)?|unit|nist|characterization):[A-Za-z_*@./-]|\b[A-Z]\w+Tests?\.\w|\b\w+DriftTests\b"
        r"|\bpb\d{2,5}[a-z]?[-_]\w|\b[Gg]oldens?\b")),
    ("a tool of the repository", re.compile(r"\bcite\.py\b|\b[a-z]+(?:_[a-z0-9]+)+\.py\b|\b\w+\.ps1\b")),
    ("an account of the work", re.compile(
        r"\b[Oo]wner(?:'s)? decision|\b[Dd]ecision [A-Z]\d{2}\b|\badjudicat\w*|\b(?:this|the independent|a) refuter\b"
        r"|\b[Bb]efore this (?:determination|entry|change)\b|\bearlier (?:revision|determination) of (?:this|the)\b"
        r"|\b[Tt]raceability[- ]inventory\b")),
)


def internal_findings(name: str, text: str) -> list[str]:
    """Each internal reference of `text`, with its line."""
    return [f"{name} line {number}: {what} in what a customer reads: …{line[max(0, found.start() - 40):found.end() + 30].strip()}…"
            for number, line in enumerate(text.split("\n"), 1)
            for what, pattern in INTERNAL
            for found in pattern.finditer(line)]


def readme_findings(text: str) -> list[str]:
    if MAINTAINERS_HEADING not in text:
        return [f"{README}: no `## For maintainers` heading; the text before it is the customer's introduction"]
    return internal_findings(README, text.split(MAINTAINERS_HEADING, 1)[0])


def _statement(root: Path) -> list[str]:
    text, _ = conformance_source.read_sources(root)   # a source out of shape is `conformance_doc.py --check`'s finding
    return internal_findings(conformance_source.PATH_REL, conformance_source.customer_text(text))


def _manual(root: Path) -> list[str]:
    return [finding for page, text in {**manual.pages(root), **manual.reference_pages(root)}.items()
            if page not in reference.UNPUBLISHED
            for finding in internal_findings(page, manual.COMMENT.sub("", text))]


def _readme(root: Path) -> list[str]:
    return readme_findings((root / README).read_text(encoding="utf-8"))


CHECKS = (
    Check("CONFORMANCE STATEMENT names no work note, repository path, test or earlier work to a customer", _statement),
    Check("CONFORMANCE README names none before the maintainers' part", _readme),
    Check("MANUAL names no work note, repository path, test or earlier work", _manual),
)


def self_test() -> list[str]:
    def kinds(line: str) -> list[str]:
        return [finding.split(": ")[1].split(" in what")[0] for finding in internal_findings("x.md", line)]

    statement = ("# S\n\ntext <!-- maintainers: witness `conformance:cases/x/pb1_a`,\n  kb/Work PB1 --> more\n\n"
                 "| K | The rule | Pinned by |\n|---|---|---|\n| a \\| b | text | `unit:XTests` |\n\n| K | V |\n|---|---|\n| `Pinned by` | v |\n")
    introduction = "# S\nplain\n## For maintainers\nkb/Work PB1\n"
    return common.self_test_arms([
        ("plain facts are clean", kinds("At `--std 85` see §7, DOC-A.1-56 and D-SWK in `docs/CONFORMANCE.md`; `src` is a name, COBOL0800 a code."), []),
        ("a work note is a finding", kinds("(PB5373)") + kinds("VCR row 7"), ["a work note"] * 2),
        ("a repository path is a finding", kinds("see scripts/spec/x") + kinds("`docs/rearchitecture/y`"), ["a repository path"] * 2),
        ("a path of the reader's own is clean", kinds("`app/src/main.cob`, https://e.com/docs/x"), []),
        ("an internal document is a finding", kinds("DESIGN-runtime-library section 4"), ["an internal document"]),
        ("a test's name is a finding", kinds("`unit:X`") + kinds("a golden") + kinds("pb317_open"), ["a test's name"] * 3),
        ("a tool is a finding", kinds("`cite.py --check`") + kinds("work_inventory.py"), ["a tool of the repository"] * 2),
        ("the history of a decision is a finding", kinds("(owner decision)") + kinds("decision R43"), ["an account of the work"] * 2),
        ("the customer's reading drops the comments and the maintainers' columns", conformance_source.customer_text(statement),
         "# S\n\ntext more\n\n| K | The rule |\n|---|---|\n| a \\| b | text |\n\n| K | V |\n|---|---|\n| `Pinned by` | v |\n"),
        ("the maintainers' part of the README is not judged", readme_findings(introduction), []),
        ("a note in the customer's part of the README is a finding", len(readme_findings("PB12 " + introduction)), 1),
        ("a README without the maintainers' heading is a finding", len(readme_findings("# S\n")), 1),
    ])
