"""docchecks/reference.py — the language and diagnostics reference (docs/manual/reference/) agree with their sources.

The reference is written by generators (scripts/docs/ref_language_85.py, ref_diagnostics.py) into pages whose hand
regions writers fill. These checks hold it true:

  * the generated pages are what their generator writes now, and every 1985 catalog rule is on exactly one page and
    mentioned there (the generators' own `findings`);
  * every link of a reference page reaches a page: another reference page, a hand-written manual page, or a rule's
    anchor in the standard appendix (which `ref_standard.plan` derives, so the check needs no rendered appendix);
  * every §-citation anywhere in docs/manual resolves (`cite.resolve`, the citation checker's own judgment);
  * every example a reference page prints (a ```cobol block whose info string states its edition and reference format,
    followed by the ```text block of what it displays) is in tests/doc-facts/reference-examples.json, which the
    Conformance test ReferenceExamplesTests compiles at that edition and runs, its output held to the page's;
  * `coverage` counts the TODO markers the writers have still to clear, page by page: reported, failing only under
    `--strict` (DESIGN-USER-DOCUMENTATION section 5).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

from . import common
from .common import Check

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "docs"))
import ref_pages  # noqa: E402
import ref_standard  # noqa: E402
import citation  # noqa: E402  (scripts/spec, on the path through common)

MANUAL = "docs/manual"
REFERENCE = "docs/manual/reference"
EXAMPLES = "tests/doc-facts/reference-examples.json"
EDITIONS = {"85": 85, "2002": 2002, "2014": 2014, "2023": 2023}
FORMATS = ("fixed", "free")
#: A fenced block: its info string and its text. An example is a ```cobol block with `edition=` and `format=`.
FENCE = re.compile(r"^```(?P<info>[^\n`]*)\n(?P<body>.*?)^```[ \t]*$", re.DOTALL | re.MULTILINE)
LINK = re.compile(r"\]\((?P<target>[^)\s]+)\)")
HTML_ID = re.compile(r"""\bid=["'](?P<id>[^"']+)["']""")


def _reference_pages(root: Path) -> dict[str, str]:
    """Every page under docs/manual/reference/, by path relative to docs/manual/ (on disk: a new page is checked before it
    is committed)."""
    base = root / MANUAL
    return {p.relative_to(base).as_posix(): p.read_text(encoding="utf-8") for p in sorted((root / REFERENCE).rglob("*.md"))}


def _manual_pages(root: Path) -> dict[str, str]:
    base = root / MANUAL
    return {p.relative_to(base).as_posix(): p.read_text(encoding="utf-8") for p in sorted(base.rglob("*.md"))
            if not p.relative_to(base).as_posix().startswith("standard/")}


def url_of(page: str) -> str:
    slug = page[:-len(".md")]
    if slug == "index":
        return ""
    return (slug[:-len("/index")] if slug.endswith("/index") else slug) + "/"


def resolve(from_url: str, link: str) -> str:
    parts = [s for s in from_url.split("/") if s]
    for seg in (s for s in link.split("/") if s):
        if seg == "..":
            if parts:
                parts.pop()
        elif seg != ".":
            parts.append(seg)
    return "/".join(parts) + "/" if parts else ""


def heading_slug(heading: str) -> str:
    out = []
    for c in heading.replace("`", "").lower():
        if c.isalnum() or c in "-_":
            out.append(c)
        elif c == " ":
            out.append("-")
    return "".join(out)


def anchors_of(text: str) -> set[str]:
    return ({heading_slug(m.group(1)) for m in re.finditer(r"^#{1,6}\s+(.+?)\s*$", text, re.MULTILINE)}
            | {m.group("id") for m in HTML_ID.finditer(text)})


def standard_anchors(root: Path) -> dict[str, set[str]]:
    """Every appendix page's URL (`standard/1985/section-vi-6/`) and the anchors on it, as ref_standard derives them."""
    out: dict[str, set[str]] = {}
    for edition in ref_standard.EDITIONS:
        plan = ref_standard.plan(edition, root)
        for page in plan.pages:
            out[f"standard/{edition}/{page.slug}/"] = set()
        for (_token, anchor), (slug, _line) in plan.anchors.items():
            out[f"standard/{edition}/{slug}/"].add(anchor)
    return out


def link_findings(reference: dict[str, str], manual: dict[str, str], standard: dict[str, set[str]]) -> list[str]:
    """Every relative link of a reference page reaches a page, and its fragment an anchor of that page."""
    by_url = {url_of(p): t for p, t in manual.items()}
    out: list[str] = []
    for page, text in reference.items():
        for m in LINK.finditer(text):
            target = m.group("target")
            if "://" in target or target.startswith("mailto:"):
                continue
            path, _, fragment = target.partition("#")
            if path and not path.endswith("/"):
                out.append(f"{page}: {target}: a page link ends in a slash")
                continue
            dest = resolve(url_of(page), path) if path else url_of(page)
            if dest in standard:
                if fragment and fragment not in standard[dest]:
                    out.append(f"{page}: {target}: the standard appendix page '{dest}' has no anchor '{fragment}'")
            elif dest in by_url:
                if fragment and fragment not in anchors_of(by_url[dest]):
                    out.append(f"{page}: {target}: '{dest}' has no anchor '{fragment}'")
            else:
                out.append(f"{page}: {target}: no page at '{dest}'")
    return out


def citation_findings(pages: dict[str, str], resolve_citation) -> list[str]:
    """Every §-citation of the manual is well formed and resolves to the text it names."""
    out: list[str] = []
    for page, text in pages.items():
        for c in citation.scan(text):
            written = text[c.start:c.end]
            if c.error:
                out.append(f"{page}: {written!r}: {c.error}")
                continue
            verdict = resolve_citation(c)
            if not verdict.ok:
                out.append(f"{page}: {written}: {verdict.message}")
    return out


def examples(pages: dict[str, str]) -> tuple[list[dict], list[str]]:
    """The examples the reference pages print, and the findings of a malformed one: a ```cobol block whose info string
    carries `edition=` and `format=` and that a ```text block follows (only blank lines between)."""
    found: list[dict] = []
    problems: list[str] = []
    for page, text in pages.items():
        fences = list(FENCE.finditer(text))
        n = 0
        for i, f in enumerate(fences):
            info = f.group("info").split()
            if not info or info[0] != "cobol" or len(info) == 1:
                continue
            attrs = dict(a.split("=", 1) for a in info[1:] if "=" in a)
            edition, fmt = attrs.get("edition"), attrs.get("format")
            where = f"{page}: example {n + 1}"
            if edition not in EDITIONS or fmt not in FORMATS:
                problems.append(f"{where}: its info string must state edition=85|2002|2014|2023 and format=fixed|free, "
                                f"not {f.group('info')!r}")
                continue
            nxt = fences[i + 1] if i + 1 < len(fences) else None
            between = text[f.end():nxt.start()] if nxt else ""
            if nxt is None or nxt.group("info").strip() != "text" or between.strip():
                problems.append(f"{where}: a ```text block of what the program displays must follow it")
                continue
            found.append({"name": f"{page[:-3].replace('/', '_')}_{n}", "page": f"{MANUAL}/{page}",
                          "edition": EDITIONS[edition], "format": fmt, "source": f.group("body"),
                          "expected": nxt.group("body")})
            n += 1
    return found, problems


def example_findings(pages: dict[str, str], committed: dict | None) -> list[str]:
    found, problems = examples(pages)
    if committed is None:
        return problems + [f"{EXAMPLES} is missing: run python scripts/doc_audits.py --write-examples"]
    if committed.get("examples") != found:
        problems.append(f"{EXAMPLES} is not the examples the reference prints: run python scripts/doc_audits.py "
                        "--write-examples")
    return problems


def _committed_examples(root: Path) -> dict | None:
    path = root / EXAMPLES
    return json.loads(path.read_text(encoding="utf-8")) if path.is_file() else None


def write_examples(root: Path) -> None:
    found, problems = examples(_reference_pages(root))
    for p in problems:
        print(f"RED  {p}")
    text = json.dumps({"comment": "GENERATED by python scripts/doc_audits.py --write-examples from the examples the "
                                  "pages of docs/manual/reference print; ReferenceExamplesTests compiles and runs each.",
                       "examples": found}, indent=2, ensure_ascii=False) + "\n"
    ref_pages.write_if_changed(root / EXAMPLES, text)
    print(f"{EXAMPLES}: {len(found)} example(s)")


def coverage(root: Path) -> list[tuple[str, int]]:
    """The TODO markers each reference page still carries, most first."""
    counts = [(p, ref_pages.todo_count(t)) for p, t in _reference_pages(root).items()]
    return sorted(((p, n) for p, n in counts if n), key=lambda x: (-x[1], x[0]))


def report_coverage(root: Path, strict: bool) -> int:
    rows = coverage(root)
    pages = _reference_pages(root)
    for page, n in rows:
        print(f"{n:3}  {page}")
    total = sum(n for _p, n in rows)
    print(f"=== REFERENCE COVERAGE: {total} TODO marker(s) on {len(rows)} of {len(pages)} pages ===")
    return 1 if strict and total else 0


def _language_findings(root: Path) -> list[str]:
    import ref_language_85
    return ref_language_85.findings(root)


def _diagnostic_findings(root: Path) -> list[str]:
    import ref_diagnostics
    return ref_diagnostics.findings(root)


def _citations(root: Path) -> list[str]:
    import cite
    return citation_findings(_manual_pages(root), cite.resolve)


CHECKS = (
    Check("REFERENCE 1985 PAGES are the generator's, every catalog rule on exactly one", _language_findings),
    Check("REFERENCE DIAGNOSTIC PAGES are the generator's, one per code", _diagnostic_findings),
    Check("REFERENCE LINKS reach a page and an anchor",
          lambda r: link_findings(_reference_pages(r), _manual_pages(r), standard_anchors(r))),
    Check("MANUAL CITATIONS resolve", _citations),
    Check("REFERENCE EXAMPLES the tests run are the pages' examples",
          lambda r: example_findings(_reference_pages(r), _committed_examples(r))),
)


class _Verdict:
    def __init__(self, ok: bool, message: str = "") -> None:
        self.ok, self.message = ok, message


def _generator_self_tests() -> list[str]:
    """The generators' own self-tests: the page format, the appendix and its anchors, the two references."""
    import ref_diagnostics
    import ref_language_85
    out: list[str] = []
    for module in (ref_pages, ref_standard, ref_diagnostics, ref_language_85):
        out += [f"{module.__name__}: {f}" for f in module.self_test()]
    return out


def self_test() -> list[str]:
    std = {"standard/1985/section-vi-6/": {"vi-6-19-4-gr3"}}
    manual = {"index.md": "# Top\n", "reference/1985/procedure-division/move-statement.md": "## Rules\n"}
    page = {"reference/1985/procedure-division/move-statement.md":
            "[GR3](../../../../standard/1985/section-vi-6/#vi-6-19-4-gr3) [up](../../../../) [r](#rules)"}
    example = ("```cobol edition=85 format=fixed\n       DISPLAY 'A'.\n```\n\n```text\nA\n```\n")
    found, problems = examples({"a/b.md": example})
    return _generator_self_tests() + common.self_test_arms([
        ("good links are clean", link_findings(page, manual, std), []),
        ("a missing appendix anchor is a finding",
         len(link_findings({"x.md": "[a](standard/1985/section-vi-6/#vi-6-19-4-gr9)"}, manual, std)), 1),
        ("a missing page is a finding", len(link_findings({"x.md": "[a](gone/)"}, manual, std)), 1),
        ("a link without its slash is a finding", len(link_findings({"x.md": "[a](gone)"}, manual, std)), 1),
        ("a missing heading is a finding", len(link_findings({"index.md": "[a](#nope)"}, manual, std)), 1),
        ("an HTML id is an anchor", anchors_of('<a id="vi-6-19"></a>x'), {"vi-6-19"}),
        ("an example is read with its edition, format and output",
         [(e["edition"], e["format"], e["source"], e["expected"]) for e in found], [(85, "fixed", "       DISPLAY 'A'.\n", "A\n")]),
        ("a well-formed example has no finding", problems, []),
        ("an example without its output is a finding", len(examples({"a.md": example.split("```text")[0]})[1]), 1),
        ("an example without its edition is a finding",
         len(examples({"a.md": example.replace("edition=85 ", "")})[1]), 1),
        ("a plain cobol block is no example", examples({"a.md": "```cobol\nX.\n```\n"}), ([], [])),
        ("a stale example file is a finding", len(example_findings({"a/b.md": example}, {"examples": []})), 1),
        ("a fresh example file is clean", example_findings({"a/b.md": example}, {"examples": found}), []),
        ("a malformed citation is a finding",
         len(citation_findings({"a.md": "see §1985: here"}, lambda c: _Verdict(True))), 1),
        ("an unresolved citation is a finding",
         len(citation_findings({"a.md": "§1985:VI.6.19.4 GR3"}, lambda c: _Verdict(False, "no such rule"))), 1),
        ("a resolved citation is clean", citation_findings({"a.md": "§1985:VI.6.19.4 GR3"}, lambda c: _Verdict(True)), []),
    ])
