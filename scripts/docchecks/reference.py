"""docchecks/reference.py — the language and diagnostics reference (docs/manual/reference/) agree with their sources.

The reference is written by generators (scripts/docs/ref_language.py, ref_language_85.py, ref_diagnostics.py) into pages whose hand
regions writers fill. These checks hold it true:

  * the generated pages are what their generator writes now, and every 1985 catalog rule is on exactly one page and
    mentioned there (the generators' own `findings`);
  * every link of a reference page reaches a page: another reference page, a hand-written manual page, or a rule's
    anchor in the standard appendix; and every link of an appendix page (its contents, and the transcription's own
    cross-references, which ref_standard points at the page that carries their target) reaches a page and an anchor.
    The appendix is judged as the bundle publishes it, rendered in memory (`ref_standard.rendered`), never from disk;
  * every §-citation anywhere in docs/manual resolves (`cite.resolve`, the citation checker's own judgment);
  * every example a reference page prints (a ```cobol block whose info string states its edition and reference format,
    followed by the ```text title="Output" block of what it displays) is in tests/doc-facts/reference-examples.json,
    which the Conformance test ReferenceExamplesTests compiles at that edition and runs, its output held to the page's;
    and every example whose info string adds `expect=CODE[,CODE...]` is there too, which the test compiles and holds to
    exactly those diagnostics at their descriptors' severity. A diagnostics page's examples draw its own code, its corrected form
    compiles clean, and a written Example region prints both (`examples`);
  * a published page prints the manual's own forms (`published_findings`): no general format opens with the
    transcription's styled `<pre>` (the site sets the line height), no page prints a bare box bar `║` of the 1985
    transcription (a level 2 box is a `.l2` highlight, `ref_standard.boxed`; a general format keeps its bars as the
    invisible characters `ref_standard.L2_BAR`), and no page names a path of the
    source repository, which is private (DESIGN-USER-DOCUMENTATION section 3), outside an HTML comment;
  * `coverage` counts the TODO markers the writers have still to clear, page by page: reported, failing only under
    `--strict` (DESIGN-USER-DOCUMENTATION section 5).
"""
from __future__ import annotations

import functools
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
#: A diagnostics page is reference/diagnostics/<code>.md, its code the stem upper-cased.
DIAGNOSTIC_PAGES = "reference/diagnostics/"
#: The facts each diagnostics page is generated from, one <CODE>.json per code: an example's expected severity comes from here.
DIAGNOSTIC_FACTS = "tests/doc-facts/diagnostics"
CODE = re.compile(r"^[A-Z]+[0-9]{4}$")
#: The keys an example's info string may state.
INFO_KEYS = ("edition", "format", "option", "expect")
#: The value of `option=`: the program is compiled with --strict, which makes an error of each code it draws.
#: What an `expect=` code carries when the source is accepted and the error's code is its warning.
ACCEPTED = ":warning"
STRICT = "strict"
#: The line a diagnostics page's Example region carries in place of its two programs when no single source file compiled
#: with no option can draw the diagnostic (a command-line option, a second compilation unit, a source file's bytes):
#: `<!-- example: none: the reason -->`.
NOT_DRAWABLE = re.compile(r"^<!-- example: none: (?P<reason>\S[^>]*?) -->$", re.MULTILINE)
#: A fenced block: its info string and its text. An example is a ```cobol block with `edition=` and `format=`.
FENCE = re.compile(r"^```(?P<info>[^\n`]*)\n(?P<body>.*?)^```[ \t]*$", re.DOTALL | re.MULTILINE)
#: The info string of the block that prints what an example displays: a `text` block titled, so the published page
#: labels it (Expressive Code prints the title over the block).
OUTPUT_INFO = 'text title="Output"'
LINK = re.compile(r"\]\((?P<target>[^)\s]+)\)")
HTML_ID = re.compile(r"""\bid=["'](?P<id>[^"']+)["']""")
#: A path of the source repository.
REPOSITORY_PATH = re.compile(r"(?<![\w/.-])(?:docs|tests|kb|src|scripts|specs|conformance-suite)/[\w.-]+(?:/[\w.-]+)*")
#: A line of running text the 1985 box encloses whole (`║<u>Format 3</u>:║`).
#: The pages written for the repository's writers and never published: the site's sync leaves them out.
UNPUBLISHED = ("reference/CONTRIBUTING.md",)


def _reference_pages(root: Path) -> dict[str, str]:
    """Every page under docs/manual/reference/, by path relative to docs/manual/ (on disk: a new page is checked before it
    is committed)."""
    base = root / MANUAL
    return {p.relative_to(base).as_posix(): p.read_text(encoding="utf-8") for p in sorted((root / REFERENCE).rglob("*.md"))}


def _manual_pages(root: Path) -> dict[str, str]:
    base = root / MANUAL
    return {p.relative_to(base).as_posix(): p.read_text(encoding="utf-8") for p in sorted(base.rglob("*.md"))
            if not p.relative_to(base).as_posix().startswith(("standard/", "conformance/"))}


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
    """The id the site gives a heading. Outside code its typography makes a dash of `--`, and an id holds no dash."""
    out = []
    prose = "".join(part if i % 2 else re.sub(r"-{2,}", "", part) for i, part in enumerate(heading.split("`")))
    for c in prose.lower():
        if c.isalnum() or c in "-_":
            out.append(c)
        elif c == " ":
            out.append("-")
    return "".join(out)


def anchors_of(text: str) -> set[str]:
    return ({heading_slug(m.group(1)) for m in re.finditer(r"^#{1,6}\s+(.+?)\s*$", text, re.MULTILINE)}
            | {m.group("id") for m in HTML_ID.finditer(text)})


def standard_pages(root: Path) -> dict[str, str]:
    """Every appendix page, by path relative to docs/manual/, as the bundle publishes it (`ref_standard.rendered`)."""
    out: dict[str, str] = {}
    for edition in ref_standard.EDITIONS:
        out.update(ref_standard.rendered(edition, root))
    return out


def standard_anchors(pages: dict[str, str]) -> dict[str, set[str]]:
    """Every appendix page's URL (`standard/1985/section-vi-6/`) and the anchors on it."""
    return {url_of(page): anchors_of(text) for page, text in pages.items()}


def link_findings(pages: dict[str, str], manual: dict[str, str], standard: dict[str, set[str]]) -> list[str]:
    """Every relative link of a page (a reference page, or an appendix page: its contents, and the transcription's own
    links, which ref_standard points at the page that carries their target) reaches a page, and its fragment an anchor
    of that page."""
    by_url = {url_of(p): t for p, t in manual.items()}
    out: list[str] = []
    for page, text in pages.items():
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


def page_code(page: str) -> str | None:
    """The diagnostic code a diagnostics page documents (`reference/diagnostics/cobol1639.md` is COBOL1639), else None."""
    if not page.startswith(DIAGNOSTIC_PAGES) or "/" in page[len(DIAGNOSTIC_PAGES):]:
        return None
    code = page[len(DIAGNOSTIC_PAGES):-len(".md")].upper()
    return code if CODE.match(code) else None


def severities(root: Path) -> dict[str, set[str]]:
    """Each diagnostic code's severities, as its descriptors state them: the facts its page is generated from."""
    out: dict[str, set[str]] = {}
    for path in sorted((root / DIAGNOSTIC_FACTS).glob("*.json")):
        facts = json.loads(path.read_text(encoding="utf-8"))
        out[facts["code"]] = {e["severity"] for e in facts["entries"]}
    return out


def published_findings(pages: dict[str, str]) -> list[str]:
    """What a published page must not print (the module docstring): the transcription's styled `<pre>`, a bare level 2
    box bar outside code, and a path of the source repository outside an HTML comment."""
    out: list[str] = []
    for page, text in pages.items():
        if page in UNPUBLISHED:
            continue
        for n, line in enumerate(text.split("\n"), start=1):
            if line.startswith(ref_standard.STYLED_PRE):
                out.append(f"{page}:{n}: a general format opens with {ref_standard.STYLED_PRE}; write <pre> (the site "
                           "sets the line height)")
            if "║" in re.sub(r"`[^`]*`|" + re.escape(ref_standard.L2_BAR), "", line):
                out.append(f"{page}:{n}: a bare box bar (║); mark level 2 text with ref_standard.boxed (the .l2 highlight)")
        visible = re.sub(r"<!--.*?-->", lambda m: "\n" * m[0].count("\n"), text, flags=re.DOTALL)
        for m in REPOSITORY_PATH.finditer(visible):
            n = visible.count("\n", 0, m.start()) + 1
            out.append(f"{page}:{n}: names the source repository's {m[0]}, which a reader cannot open; name the "
                       "document it is (the conformance statement, the standard)")
    return out


def _example_region_written(text: str) -> bool:
    try:
        region = ref_pages.hand_text(text, "example")
    except ref_pages.PageError:
        return False            # the generator's check reports the malformed page
    return bool(region.strip()) and ref_pages.todo_count(region) == 0


def _info(info: list[str]) -> dict[str, str] | None:
    """An example's info-string attributes, or None when one is not `key=value`, is not a key of INFO_KEYS or repeats."""
    pairs = [a.split("=", 1) for a in info]
    if any(len(p) != 2 or p[0] not in INFO_KEYS for p in pairs) or len({p[0] for p in pairs}) != len(pairs):
        return None
    return dict(pairs)


def _expected_diagnostics(codes_text: str, own: str | None, severity: dict[str, set[str]], strict: bool) -> tuple[list[dict], str]:
    """The diagnostics an `expect=` value names, each with its one severity (an error in a `strict` compile, and a warning where
    `CODE:warning` says that a relaxed rule accepts the form), or the finding that refuses it."""
    accepted = {c.removesuffix(ACCEPTED) for c in codes_text.split(",") if c.endswith(ACCEPTED)}
    codes = [c.removesuffix(ACCEPTED) for c in codes_text.split(",")]
    if any(not CODE.match(c) for c in codes) or len(set(codes)) != len(codes):
        return [], f"expect= lists diagnostic codes as their pages write them, upper case, comma-separated, each once: " \
                   f"not {codes_text!r}"
    unknown = [c for c in codes if c not in severity]
    if unknown:
        return [], f"expect= names {', '.join(unknown)}, which no diagnostic of the compiler has ({DIAGNOSTIC_FACTS})"
    if accepted and (strict or any(severity[c] != {"error"} for c in accepted)):
        return [], f"expect= marks {', '.join(sorted(accepted))} with {ACCEPTED}: only a code that is an error is so marked, and not with option=strict"
    split = [] if strict else [c for c in codes if len(severity[c]) != 1]
    if split:
        return [], f"the descriptors of {', '.join(split)} disagree on the severity, so the example cannot state one"
    if own is not None and own not in codes:
        return [], f"an example on the page of {own} draws {own}, not only {', '.join(codes)}"
    return [{"code": c, "severity": "error" if strict else "warning" if c in accepted else next(iter(severity[c]))} for c in codes], ""


def examples(pages: dict[str, str], severity: dict[str, set[str]]) -> tuple[list[dict], list[dict], list[str]]:
    """The examples the reference pages print (programs that run, programs that draw diagnostics), and the findings.

    An example is a ```cobol block whose info string states `edition=` and `format=`. Without `expect=` it runs: the
    ```text title="Output" block of what it displays follows it (only blank lines between). With
    `expect=CODE[,CODE...]` it draws
    exactly those diagnostics, each at the severity its descriptors state (`severity`, the facts its page is generated
    from), and no output block follows it. `option=strict` beside it compiles it with --strict, for source the compiler accepts
    with a warning, and each code is an error; `CODE:warning` is an error's code drawn as the warning of such source. On a diagnostics page every `expect=` names the page's own code, every
    example that runs is a corrected form and must compile with no diagnostic at all (`clean`), and a written Example
    region prints at least one of each, or carries the NOT_DRAWABLE line with its reason."""
    found: list[dict] = []
    diagnosed: list[dict] = []
    problems: list[str] = []
    for page, text in pages.items():
        own = page_code(page)
        fences = list(FENCE.finditer(text))
        n = drawn = corrected = 0
        for i, f in enumerate(fences):
            info = f.group("info").split()
            if not info or info[0] != "cobol" or len(info) == 1:
                continue
            attrs = _info(info[1:])
            where = f"{page}: example {n + 1}"
            if (attrs is None or attrs.get("edition") not in EDITIONS or attrs.get("format") not in FORMATS
                    or attrs.get("option", STRICT) != STRICT or ("option" in attrs and "expect" not in attrs)):
                problems.append(f"{where}: its info string must state edition=85|2002|2014|2023 and format=fixed|free, "
                                f"may state expect=CODE[,CODE...] and with it option=strict, each once, and nothing else: not {f.group('info')!r}")
                continue
            nxt = fences[i + 1] if i + 1 < len(fences) else None
            between = text[f.end():nxt.start()] if nxt else ""
            output_follows = nxt is not None and nxt.group("info").strip() == OUTPUT_INFO and not between.strip()
            example = {"name": f"{page[:-3].replace('/', '_')}_{n}", "page": f"{MANUAL}/{page}",
                       "edition": EDITIONS[attrs["edition"]], "format": attrs["format"], "source": f.group("body")}
            if "expect" in attrs:
                expected, refusal = _expected_diagnostics(attrs["expect"], own, severity, "option" in attrs)
                if refusal:
                    problems.append(f"{where}: {refusal}")
                    continue
                if output_follows:
                    problems.append(f"{where}: a program that draws a diagnostic has no output block; its corrected form, "
                                    "an example that runs, carries the output")
                    continue
                diagnosed.append({**example, **({"strict": True} if "option" in attrs else {}), "diagnostics": expected})
                drawn += 1
            else:
                if not output_follows:
                    problems.append(f"{where}: a ```{OUTPUT_INFO} block of what the program displays must follow it")
                    continue
                found.append({**example, "expected": nxt.group("body"), **({"clean": True} if own else {})})
                corrected += 1
            n += 1
        if own is not None and _example_region_written(text) and not NOT_DRAWABLE.search(text):
            if not drawn:
                problems.append(f"{page}: the Example region is written but prints no program that draws {own} "
                                f"(```cobol edition=.. format=.. expect={own})")
            if not corrected:
                problems.append(f"{page}: the Example region is written but prints no corrected form (an example that "
                                f"runs, followed by its ```{OUTPUT_INFO} block)")
    return found, diagnosed, problems


def example_findings(pages: dict[str, str], severity: dict[str, set[str]], committed: dict | None) -> list[str]:
    found, diagnosed, problems = examples(pages, severity)
    if committed is None:
        return problems + [f"{EXAMPLES} is missing: run python scripts/doc_audits.py --write-examples"]
    if committed.get("examples") != found or committed.get("diagnostic_examples") != diagnosed:
        problems.append(f"{EXAMPLES} is not the examples the reference prints: run python scripts/doc_audits.py "
                        "--write-examples")
    return problems


def _committed_examples(root: Path) -> dict | None:
    path = root / EXAMPLES
    return json.loads(path.read_text(encoding="utf-8")) if path.is_file() else None


def write_examples(root: Path) -> None:
    found, diagnosed, problems = examples(_reference_pages(root), severities(root))
    for p in problems:
        print(f"RED  {p}")
    text = json.dumps({"comment": "GENERATED by python scripts/doc_audits.py --write-examples from the examples the "
                                  "pages of docs/manual/reference print; ReferenceExamplesTests compiles and runs each "
                                  "of `examples`, and compiles each of `diagnostic_examples` requiring its diagnostics.",
                       "examples": found, "diagnostic_examples": diagnosed}, indent=2, ensure_ascii=False) + "\n"
    ref_pages.write_if_changed(root / EXAMPLES, text)
    print(f"{EXAMPLES}: {len(found)} example(s), {len(diagnosed)} diagnostic example(s)")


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


def _current_language_findings(root: Path) -> list[str]:
    import ref_language
    return ref_language.findings(root)


def _language_findings(root: Path) -> list[str]:
    import ref_language_85
    return ref_language_85.findings(root)


def _diagnostic_findings(root: Path) -> list[str]:
    import ref_diagnostics
    return ref_diagnostics.findings(root)


def _compiler_findings(root: Path) -> list[str]:
    import ref_compiler
    return ref_compiler.findings(root)


def _runtime_findings(root: Path) -> list[str]:
    import ref_runtime
    return ref_runtime.findings(root)


@functools.lru_cache(maxsize=None)
def _standard_pages(root: Path) -> dict[str, str]:
    return standard_pages(root)


@functools.lru_cache(maxsize=None)
def _standard_anchors(root: Path) -> dict[str, set[str]]:
    return standard_anchors(_standard_pages(root))


def _citations(root: Path) -> list[str]:
    import cite
    return citation_findings(_manual_pages(root), cite.resolve)


CHECKS = (
    Check("REFERENCE LANGUAGE PAGES are the generator's, every rule of a page mentioned there", _current_language_findings),
    Check("REFERENCE 1985 PAGES are the generator's, every catalog rule on exactly one", _language_findings),
    Check("REFERENCE DIAGNOSTIC PAGES are the generator's, one per code", _diagnostic_findings),
    Check("REFERENCE COMMAND-LINE and EDITION MATRIX pages are the generator's", _compiler_findings),
    Check("REFERENCE RUNTIME PAGES are what the runtime's conditions and messages say", _runtime_findings),
    Check("REFERENCE LINKS reach a page and an anchor",
          lambda r: link_findings(_reference_pages(r), _manual_pages(r), _standard_anchors(r))),
    Check("STANDARD APPENDIX LINKS reach a page and an anchor",
          lambda r: link_findings(_standard_pages(r), _manual_pages(r), _standard_anchors(r))),
    Check("MANUAL CITATIONS resolve", _citations),
    Check("MANUAL PAGES print the published forms: no styled <pre>, no boxed text line, no repository path",
          lambda r: published_findings(_manual_pages(r))),
    Check("REFERENCE EXAMPLES the tests run are the pages' examples",
          lambda r: example_findings(_reference_pages(r), severities(r), _committed_examples(r))),
)


class _Verdict:
    def __init__(self, ok: bool, message: str = "") -> None:
        self.ok, self.message = ok, message


def _generator_self_tests() -> list[str]:
    """The generators' own self-tests: the page format, the appendix and its anchors, the two references."""
    import ref_compiler
    import ref_diagnostics
    import ref_language
    import ref_language_85
    import ref_runtime
    out: list[str] = []
    for module in (ref_pages, ref_standard, ref_compiler, ref_runtime, ref_diagnostics, ref_language_85, ref_language):
        out += [f"{module.__name__}: {f}" for f in module.self_test()]
    return out


def self_test() -> list[str]:
    std = {"standard/1985/section-vi-6/": {"vi-6-19-4-gr3"}}
    manual = {"index.md": "# Top\n", "reference/1985/procedure-division/move-statement.md": "## Rules\n"}
    page = {"reference/1985/procedure-division/move-statement.md":
            "[GR3](../../../../standard/1985/section-vi-6/#vi-6-19-4-gr3) [up](../../../../) [r](#rules)"}
    example = ("```cobol edition=85 format=fixed\n       DISPLAY 'A'.\n```\n\n```text title=\"Output\"\nA\n```\n")
    sev = {"COBOL1639": {"error"}, "COBOL7609": {"warning"}, "COBOL0900": {"error"}, "COBOL9999": {"error", "warning"}}
    found, diagnosed, problems = examples({"a/b.md": example}, sev)
    drawing = "```cobol edition=85 format=fixed expect=COBOL1639\n       DISPLAY NOSUCH.\n```\n\n"
    diag = "reference/diagnostics/cobol1639.md"
    region = "<!-- hand:example -->\n{}<!-- /hand:example -->\n"
    written = region.format(drawing + example)
    d_found, d_diagnosed, d_problems = examples({diag: written}, sev)

    def n_problems(pages: dict[str, str]) -> int:
        return len(examples(pages, sev)[2])

    return _generator_self_tests() + common.self_test_arms([
        ("good links are clean", link_findings(page, manual, std), []),
        ("a missing appendix anchor is a finding",
         len(link_findings({"x.md": "[a](standard/1985/section-vi-6/#vi-6-19-4-gr9)"}, manual, std)), 1),
        ("a missing page is a finding", len(link_findings({"x.md": "[a](gone/)"}, manual, std)), 1),
        ("a link without its slash is a finding", len(link_findings({"x.md": "[a](gone)"}, manual, std)), 1),
        ("a missing heading is a finding", len(link_findings({"index.md": "[a](#nope)"}, manual, std)), 1),
        ("an HTML id is an anchor", anchors_of('<a id="vi-6-19"></a>x'), {"vi-6-19"}),
        ("an option's heading has an id without its dashes", anchors_of("### --flag-extensions\n"), {"flag-extensions"}),
        ("an appendix page's anchors are the ids and headings it carries",
         standard_anchors({"standard/2023/index.md": "## Contents\n", "standard/2023/clause-6.md": '<a id="s-6"></a>x'}),
         {"standard/2023/": {"contents"}, "standard/2023/clause-6/": {"s-6"}}),
        ("an appendix cross-reference left pointing at its own page, whose target is on another, is a finding",
         len(link_findings({"standard/2023/annex-g.md": "[6.2.3.1](#s-6)"}, manual,
                           {"standard/2023/annex-g/": set(), "standard/2023/clause-6/": {"s-6"}})), 1),
        ("an appendix cross-reference pointed at the page that carries its target is clean",
         link_findings({"standard/2023/annex-g.md": "[6.2.3.1](../clause-6/#s-6)",
                        "standard/2023/index.md": "[G](annex-g/) [6](clause-6/#s-6)"}, manual,
                       {"standard/2023/": set(), "standard/2023/annex-g/": set(), "standard/2023/clause-6/": {"s-6"}}), []),
        ("an example is read with its edition, format and output",
         [(e["edition"], e["format"], e["source"], e["expected"]) for e in found], [(85, "fixed", "       DISPLAY 'A'.\n", "A\n")]),
        ("a well-formed example has no finding", problems, []),
        ("an example off a diagnostics page is not held clean", "clean" in found[0], False),
        ("an example without its output is a finding", n_problems({"a.md": example.split("```text")[0]}), 1),
        ("an output block without its title is a finding",
         n_problems({"a.md": example.replace(' title="Output"', "")}), 1),
        ("an example without its edition is a finding", n_problems({"a.md": example.replace("edition=85 ", "")}), 1),
        ("an unknown info key is a finding", n_problems({"a.md": example.replace("format=fixed", "format=fixed expects=X")}), 1),
        ("a repeated info key is a finding", n_problems({"a.md": example.replace("format=fixed", "format=fixed format=free")}), 1),
        ("a plain cobol block is no example", examples({"a.md": "```cobol\nX.\n```\n"}, sev), ([], [], [])),
        ("a diagnostic example is read with its codes and their severities",
         [(e["name"], e["edition"], e["diagnostics"]) for e in d_diagnosed],
         [("reference_diagnostics_cobol1639_0", 85, [{"code": "COBOL1639", "severity": "error"}])]),
        ("a program compiled with --strict draws each code as an error",
         [(e.get("strict"), e["diagnostics"]) for e in examples({"a.md": drawing.replace("expect=COBOL1639", "option=strict expect=COBOL7609")}, sev)[1]],
         [(True, [{"code": "COBOL7609", "severity": "error"}])]),
        ("an error's code marked as a warning is drawn as one",
         [e["diagnostics"] for e in examples({"a.md": drawing.replace("expect=COBOL1639", "expect=COBOL1639:warning")}, sev)[1]],
         [[{"code": "COBOL1639", "severity": "warning"}]]),
        ("a warning's code is not so marked", n_problems({"a.md": drawing.replace("COBOL1639", "COBOL7609:warning")}), 1),
        ("no code is so marked in a strict compile",
         n_problems({"a.md": drawing.replace("expect=COBOL1639", "option=strict expect=COBOL1639:warning")}), 1),
        ("an option other than strict is a finding", n_problems({"a.md": drawing.replace("expect=", "option=permissive expect=")}), 1),
        ("a program that runs has no option", n_problems({"a.md": example.replace("format=fixed", "format=fixed option=strict")}), 1),
        ("a page's drawing program and its corrected form have no finding", d_problems, []),
        ("the corrected form on a diagnostics page must compile clean", [e.get("clean") for e in d_found], [True]),
        ("several codes are read in order",
         [e["diagnostics"] for e in examples({"a.md": drawing.replace("expect=COBOL1639", "expect=COBOL7609,COBOL1639")},
                                            sev)[1]],
         [[{"code": "COBOL7609", "severity": "warning"}, {"code": "COBOL1639", "severity": "error"}]]),
        ("a drawing program that expects another page's code is a finding, and leaves the region without its own",
         n_problems({diag: region.format(drawing.replace("COBOL1639", "COBOL0900") + example)}), 2),
        ("a drawing program that adds a code to the page's own is clean",
         n_problems({diag: region.format(drawing.replace("COBOL1639", "COBOL1639,COBOL0900") + example)}), 0),
        ("a code no diagnostic has is a finding", n_problems({"a.md": drawing.replace("COBOL1639", "COBOL1234")}), 1),
        ("a lower-case code is a finding", n_problems({"a.md": drawing.replace("COBOL1639", "cobol1639")}), 1),
        ("a repeated code is a finding", n_problems({"a.md": drawing.replace("COBOL1639", "COBOL1639,COBOL1639")}), 1),
        ("a code whose descriptors disagree on the severity is a finding",
         n_problems({"a.md": drawing.replace("COBOL1639", "COBOL9999")}), 1),
        ("a drawing program followed by an output block is a finding",
         n_problems({"a.md": drawing + "```text title=\"Output\"\nA\n```\n"}), 1),
        ("a written Example region with no drawing program is a finding", n_problems({diag: region.format(example)}), 1),
        ("a written Example region with no corrected form is a finding", n_problems({diag: region.format(drawing)}), 1),
        ("a written Example region with neither is two findings", n_problems({diag: region.format("Text only.\n")}), 2),
        ("an Example region still marked TODO is not yet held",
         n_problems({diag: region.format("<!-- TODO(writer): example -->\n")}), 0),
        ("the not-drawable line with its reason stands for the two programs",
         n_problems({diag: region.format("<!-- example: none: it needs --flag-extensions -->\n")}), 0),
        ("the not-drawable line without a reason is no excuse",
         n_problems({diag: region.format("<!-- example: none:  -->\n")}), 2),
        ("the page code of a diagnostics page", (page_code(diag), page_code("reference/diagnostics/index.md"),
                                                page_code("reference/1985/x/cobol1639.md")), ("COBOL1639", None, None)),
        ("a stale example file is a finding",
         len(example_findings({"a/b.md": example}, sev, {"examples": [], "diagnostic_examples": []})), 1),
        ("a stale diagnostic extract is a finding",
         len(example_findings({diag: written}, sev, {"examples": d_found, "diagnostic_examples": []})), 1),
        ("a fresh example file is clean",
         example_findings({diag: written}, sev, {"examples": d_found, "diagnostic_examples": d_diagnosed}), []),
        ("a published page with the manual's forms is clean",
         published_findings({"reference/a.md": "<u>Format 3</u> (high level):\n\n<pre>\n" + ref_standard.boxed(["║ <u>ADD</u> ║"])[0]
                                               + "\n</pre>\n<!-- GENERATED by scripts/docs/ref_language_85.py -->\n"
                                               "- `cases/x/y`\n"}), []),
        ("a path into the conformance suite is a finding", len(published_findings({"a.md": "- `conformance-suite/cases/x/y`\n"})), 1),
        ("a styled <pre> is a finding",
         len(published_findings({"a.md": '<pre style="line-height:1">\nX\n</pre>\n'})), 1),
        ("a bare box bar is a finding", len(published_findings({"reference/a.md": "║<u>Format 3</u>:║\n"})), 1),
        ("a bare box bar in a general format is a finding", len(published_findings({"a.md": "<pre>\n║ <u>REPLACE</u> ║\n</pre>\n"})), 1),
        ("a box bar quoted in code is the printed page's own", published_findings({"a.md": "The page prints `║x║`.\n"}), []),
        ("a repository path is a finding, with its line",
         published_findings({"a.md": "One.\nA reading (docs/CONFORMANCE.md) is not the standard.\n"}),
         ["a.md:2: names the source repository's docs/CONFORMANCE.md, which a reader cannot open; name the document "
          "it is (the conformance statement, the standard)"]),
        ("a URL's path is no repository path",
         published_findings({"a.md": "(https://www.wiseowlsoftware.com/cobol/docs/next/reference/)"}), []),
        ("the writers' brief is not published", published_findings({"reference/CONTRIBUTING.md": "see docs/x.md"}), []),
        ("a malformed citation is a finding",
         len(citation_findings({"a.md": "see §1985: here"}, lambda c: _Verdict(True))), 1),
        ("an unresolved citation is a finding",
         len(citation_findings({"a.md": "§1985:VI.6.19.4 GR3"}, lambda c: _Verdict(False, "no such rule"))), 1),
        ("a resolved citation is clean", citation_findings({"a.md": "§1985:VI.6.19.4 GR3"}, lambda c: _Verdict(True)), []),
    ])
