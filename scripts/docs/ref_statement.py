#!/usr/bin/env python3
"""ref_statement.py — THE CONFORMANCE STATEMENT AS PAGES OF THE MANUAL, one stable address for every entry.

    python scripts/docs/ref_statement.py --write [--root TREE]   # docs/manual/conformance/
    python scripts/docs/ref_statement.py --link [--root TREE]    # every manual page's mentions of an entry become links
    python scripts/docs/ref_statement.py --self-test

The text is the customer's reading of docs/conformance/ (`conformance_source.customer_text`), the text a package carries
as docs/CONFORMANCE.md, unchanged but for its layout:

* a numbered section is the page `section-<number>`, and `index.md` opens with the statement's own head and lists them;
* a determination of sections 3 and 3.1 is a page of its own, `conformance/decisions/<key>/`, which its section lists;
* a table row carries the anchor of its key (`section-7/#doc-a-1-56`), a `#### <key>` block its heading's;
* a citation, an entry's key and a section reference (`§7`) are links.

The pages are a pure function of docs/conformance/, so they are not committed (docs/manual/conformance/ is ignored by
git); scripts/docs/bundle.py puts them into a release's manual. `--link` rewrites the manual's pages in place: it is for an exported tree that is about to be published.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "spec")]
import citation  # noqa: E402
import conformance_source as source  # noqa: E402
import ref_pages  # noqa: E402
import ref_standard  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
OUT = "docs/manual/conformance"
OUT_URL = "conformance"
TITLE = "Conformance statement"
INTRODUCTION = """The COBOL standards let an implementation choose in many places, and ask it to tell its users what it chose. This is that
statement for Wise Owl COBOL, for COBOL-85, COBOL-2002, COBOL-2014 and COBOL-2023. The compiler's messages and this manual
name its sections and its entries, such as "§7, DOC-A.1-56" or "D-SWK".

| You want to know | Read |
|---|---|
| Is a part of the language supported? | §1, then §2 (processor-dependent elements), §4 and §5 (optional modules) |
| What does the compiler do where COBOL-2023 leaves the choice? | §7, one row for each item of the standard's own list |
| The same for COBOL-2002 and COBOL-2014 | §10 and §11, and §12 to §14 |
| How is a rule read that can be read in two ways? | §3, one entry for each decision |
| Which extensions are there? | §3.2 |
| What does the compiler claim for COBOL-85? | §9, and §3.3 to §3.13 |
"""

_KEY = r"(?:20(?:02|14)-)?DOC-[A-C]\.\d+-\d+[a-z]?|D-[A-Z0-9]+(?:-[A-Z0-9]+)*"
KEY = re.compile(rf"(?<![\w-])(?:{_KEY})(?![\w-])")
SECTION = re.compile(r"(?<![\w.:§])§(\d{1,2}(?:\.\d{1,2})*)(?![\d:]|\.\d)")
PHRASE = re.compile(r"\bconformance\s+statement\b")
#: What no link may enter: a fence, a heading, a comment, a code span, a link, a tag.
OPAQUE = re.compile(r"^(?P<fence>```+|~~~+).*?^(?P=fence)[ \t]*$|^#{1,6} [^\n]*$|<!--.*?-->|(?P<tick>`+)(?:(?!\n\n).)+?(?P=tick)"
                    r"|\[(?:(?!\n\n)[^\[\]])*\]\([^)\s]*\)|<pre\b.*?</pre>|</?[A-Za-z][^<>\n]*>", re.S | re.M)
BULLET = re.compile(r"- \*\*(.+?)\*\*\s*(.*)\Z", re.S)


def anchor(key: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", key.lower()).strip("-")


def url_of(path: str) -> str:
    """The URL of a page of the manual, relative to the manual's root, from its path under docs/manual/."""
    return re.sub(r"(?:(?<=/)|^)index$", "", path.removesuffix(".md"))


class Statement:
    """The statement cut into pages: `pages` gives each page's text by its path under docs/manual/, `address` holds each
    entry's URL and `sections` each section's."""

    def __init__(self, text: str, repo: Path = REPO) -> None:
        self.repo = repo
        self.doc = source.Conformance(text)
        self.numbers = self.doc.numbers()
        self.sections = {n: f"{OUT_URL}/section-{n.replace('.', '-')}/" for n in self.numbers}
        self.shapes = {n: self.doc.shape(n) for n in self.numbers}
        self.address: dict[str, str] = {}
        for number, shape in self.shapes.items():
            for entry in (*shape.entries, *shape.bodies):
                self.address.setdefault(entry.key, f"{OUT_URL}/decisions/{anchor(entry.key)}/" if shape.kind == source.BULLETS
                                        else f"{self.sections[number]}#{anchor(entry.key)}")

    def linked(self, text: str, page: str, own: str = "", citations: bool = True) -> str:
        """`text` with every citation, entry key (but `own`) and section reference a link from the page at `page`."""
        def key(m: re.Match) -> str:
            to = self.address.get(m[0]) if m[0] != own else None
            return f"[{m[0]}]({ref_standard.relative(page, to)})" if to else m[0]

        def section(m: re.Match) -> str:
            to = self.sections.get(m[1])
            return f"[{m[0]}]({ref_standard.relative(page, to)})" if to and to != page else m[0]

        def prose(part: str) -> str:
            part = KEY.sub(key, part)
            return SECTION.sub(section, part) if citations else part

        def cited(part: str) -> str:
            if not citations:
                return prose(part)
            out, at = [], 0
            for c in citation.scan(part):
                out.append(prose(part[at:c.start]))
                written = part[c.start:c.end]
                out.append(written if c.error else ref_standard.link(c, page, self.repo, text=" ".join(written.split())))
                at = c.end
            return "".join([*out, prose(part[at:])])

        def opaque(m: re.Match) -> str:
            inner = m[0].strip("`")
            if m["tick"] and (KEY.fullmatch(inner) or citations and inner.startswith("§")):
                return cited(inner)
            return m[0]

        out, at = [], 0
        for m in OPAQUE.finditer(text):
            out += [cited(text[at:m.start()]), opaque(m)]
            at = m.end()
        return "".join([*out, cited(text[at:])])

    def pages(self) -> dict[str, str]:
        out: dict[str, str] = {}
        first = self.doc.text.index(self.doc.section(self.numbers[0]).heading)
        head = self.doc.text[:first].split("\n", 1)[1].strip()
        titles = {n: self.title(n) for n in self.numbers}
        page = f"{OUT_URL}/"
        contents = "\n".join(f"{'  ' * n.count('.')}- [{titles[n]}]({ref_standard.relative(page, self.sections[n])})"
                             for n in self.numbers)
        body = f"{self.linked(INTRODUCTION, page)}\n{self.linked(head, page)}\n\n## Contents\n\n{contents}"
        out[f"{OUT_URL}/index.md"] = self.page(TITLE, "What Wise Owl COBOL supports, and what it does where the standard leaves "
                                               "the choice to the implementor.", 0, body, label="Overview")
        for order, number in enumerate(self.numbers, 1):
            path = self.sections[number].rstrip("/") + ".md"
            out[path] = self.page(titles[number], f"The Wise Owl COBOL conformance statement, section {number}.", order,
                                  self.section_body(number, out), toc=self.shapes[number].kind)
        return out

    def title(self, number: str) -> str:
        """A section's heading without its closing parenthesis of citations."""
        words = self.doc.section(number).heading.lstrip("# ").replace("`", "")
        return re.sub(r"\s*\((?:[^()]|\([^()]*\))*§(?:[^()]|\([^()]*\))*\)\s*$", "", words).strip()

    @staticmethod
    def page(title: str, description: str, order: int, body: str, label: str | None = None, toc: str = "",
             hidden: bool = False) -> str:
        extra = [("tableOfContents", "false")] if toc in (source.TABLE, source.BULLETS) else []
        text = ref_pages.frontmatter(title, description, order, extra, label=label)
        if hidden:
            text = text.replace("sidebar:\n", "sidebar:\n  hidden: true\n", 1)
        return text + re.sub(r"\n{3,}", "\n\n", body).strip("\n") + "\n"

    def section_body(self, number: str, out: dict[str, str]) -> str:
        """The text of a section's page; the pages of its determinations are added to `out`."""
        shape, page = self.shapes[number], self.sections[number]
        parts = [self.linked(shape.preamble, page)]
        if shape.kind == source.BULLETS:
            listing = []
            for order, entry in enumerate(shape.entries):
                title, text = self.determination(entry)
                url = self.address[entry.key]
                short = re.sub(r"\s*\((?=[^()]*§)(?:[^()]|\b[a-z]\)|\([^()]*\))*\)", "", title).replace("`", "")
                out[url.rstrip("/") + ".md"] = self.page(
                    ref_standard.clip(short, 160).rstrip("."),
                    f"The Wise Owl COBOL conformance statement, section {number}: entry {entry.key}.", order,
                    f"**{self.linked(title, url, entry.key)}**\n\n{self.linked(text, url, entry.key)}\n\n"
                    f"[Section {number} of the conformance statement]({ref_standard.relative(url, page)})", hidden=True)
                rest = title.removeprefix(entry.key).lstrip(" —-:")
                listing.append(f"- [{entry.key}]({ref_standard.relative(page, url)}): {self.linked(rest, page)}")
            parts.append("\n".join(listing))
        elif shape.kind == source.TABLE:
            rows = [f'| <span id="{anchor(e.key)}"></span>' + self.linked(e.text, page, e.key)[1:].lstrip() for e in shape.entries]
            parts.append("\n".join([shape.table_head, *rows]))
            parts += [f"## {b.key}: details\n\n{self.linked(b.text, page, b.key)}" for b in shape.bodies]
        else:
            parts += [f'<span id="{anchor(e.key)}"></span>\n\n## {e.key}\n\n{self.linked(e.text, page, e.key)}'
                      for e in shape.entries]
        if shape.epilogue:
            parts.append(self.linked(shape.epilogue, page))
        return "\n\n".join(p for p in parts if p)

    @staticmethod
    def determination(entry: source.Entry) -> tuple[str, str]:
        """(its bold title on one line, its text without the bullet's indentation)"""
        text = re.sub(r"^  ", "", entry.text, flags=re.M)
        m = BULLET.match(text)
        if m is None:
            raise ValueError(f"{entry.key}: an entry with no bold title")
        return " ".join(m[1].split()), m[2]

    def link_page(self, text: str, page: str) -> str:
        """A page of the manual with its mentions of an entry, and its first of the statement, links."""
        end = text.find("\n---\n", 4) + 5 if text.startswith("---\n") else 0
        body = self.linked(text[end:], page, citations=False)
        at = 0
        for m in [*OPAQUE.finditer(body), None]:
            found = PHRASE.search(body, at, m.start() if m else len(body))
            if found:
                to = ref_standard.relative(page, f"{OUT_URL}/")
                body = f"{body[:found.start()]}[{found[0]}]({to}){body[found.end():]}"
                break
            if m:
                at = m.end()
        return text[:end] + body


def load(root: Path = REPO) -> Statement:
    text, findings = source.read_sources(root)
    if findings:
        raise ValueError(f"docs/conformance does not render: {findings[0]}")
    return Statement(source.customer_text(text), root)


def write(root: Path = REPO) -> int:
    statement = load(root)
    pages = statement.pages()
    base = root / "docs/manual"
    wrote = sum(ref_pages.write_if_changed(base / rel, text) for rel, text in pages.items())
    for old in (root / OUT).rglob("*.md"):
        if old.relative_to(base).as_posix() not in pages:
            old.unlink()
    print(f"conformance statement: {len(pages)} pages ({wrote} written), {len(statement.address)} entries")
    return 0


def link(root: Path = REPO) -> int:
    statement = load(root)
    base, changed = root / "docs/manual", 0
    for path in sorted(base.rglob("*.md")):
        rel = path.relative_to(base).as_posix()
        if rel.startswith((f"{OUT_URL}/", "standard/")) or rel == "reference/CONTRIBUTING.md":
            continue
        changed += ref_pages.write_if_changed(path, statement.link_page(path.read_text(encoding="utf-8"), url_of(rel)))
    print(f"conformance statement: {changed} pages of the manual linked to it")
    return 0


def self_test() -> list[str]:
    """The pages and links of the statement itself: every entry has an address its page answers, every link a target."""
    failures: list[str] = []
    s = load()
    pages = s.pages()
    here = {url_of(rel).rstrip("/") + "/": text for rel, text in pages.items()}
    for key, to in s.address.items():
        page, _, fragment = to.partition("#")
        if page not in here or fragment and f'id="{fragment}"' not in here[page]:
            failures.append(f"{key}: its address {to} names no page or anchor")
    for page, text in here.items():
        for m in re.finditer(r"\]\(((?:\.\./)+)([^)#]*)", text):
            if m[1].count("../") != page.count("/"):
                failures.append(f"{page}: {m[0]} leaves the manual's root")
            elif m[2].startswith(OUT_URL) and m[2] not in here:
                failures.append(f"{page}: {m[0]} names no page")
    sample = "---\ntitle: x\n---\nSee D-SWK, `D-SWK`, `X D-SWK` and [D-SWK](a/) of the conformance statement.\n## D-SWK\n"
    want = ("---\ntitle: x\n---\nSee [D-SWK](../../conformance/decisions/d-swk/), [D-SWK](../../conformance/decisions/d-swk/), "
            "`X D-SWK` and [D-SWK](a/) of the [conformance statement](../../conformance/).\n## D-SWK\n")
    if (got := s.link_page(sample, "a/b")) != want:
        failures.append(f"link_page: {got!r}")
    return failures


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--write", action="store_true")
    group.add_argument("--link", action="store_true")
    group.add_argument("--self-test", action="store_true")
    parser.add_argument("--root", type=Path, default=REPO)
    args = parser.parse_args()
    if args.self_test:
        failures = self_test()
        for f in failures:
            print(f"FAIL  {f}")
        print(f"=== REF STATEMENT: SELF-TEST {'FAIL' if failures else 'PASS'} ===")
        return 1 if failures else 0
    return write(args.root) if args.write else link(args.root)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
