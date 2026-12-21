#!/usr/bin/env python3
"""ref_pages.py — THE ONE PAGE FORMAT of the generated manual chapters: generated text, hand-written regions, TODO markers.

    python scripts/docs/ref_pages.py --self-test

A generated page of docs/manual/reference/ is written by its generator from a TEMPLATE: an ordered list of parts, each
either GENERATED text the generator owns or a HAND-WRITTEN region a writer owns. On disk a hand-written region is fenced

    <!-- hand:purpose -->
    ... the writer's text ...
    <!-- /hand:purpose -->

and a generated section

    <!-- generated:editions -->
    ... text the generator rewrites on every run ...
    <!-- /generated:editions -->

Everything outside a hand-written region is the generator's: its frontmatter, its headings, its generated sections. A
run reads the page's hand-written regions, renders the template with them (a region the page does not have yet takes the
template's SEED), and writes the result, so a writer's text survives every regeneration and the generated text is always
the generator's current output. `render(template, existing) == existing` is the freshness check: a page whose generated
text a hand edit changed, or whose data moved, is stale.

A region the page holds and the template no longer names is an error, never a silent drop of a writer's text: rename the
region in the page and the template together.

THE TODO MARKER, `<!-- TODO(writer): <what> -->`, is what a seed leaves where a writer has work to do. `todo_count`
counts them per page; the coverage report sums them (docchecks/reference.py), and its `--strict` flag makes any marker
a finding once the writers have finished.
"""
from __future__ import annotations

import json
import re
import sys
from collections.abc import Iterable, Sequence
from dataclasses import dataclass
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

#: A region's name: lower-case letters, digits and hyphens.
_NAME = r"[a-z][a-z0-9-]*"
HAND_OPEN = re.compile(rf"^<!-- hand:({_NAME}) -->$", re.MULTILINE)
HAND_CLOSE = re.compile(rf"^<!-- /hand:({_NAME}) -->$", re.MULTILINE)
#: The writer's work marker a seed leaves (`<!-- TODO(writer): purpose -->`).
TODO = re.compile(r"<!-- TODO\(writer\): ([^>]*?) -->")
FRONTMATTER = re.compile(r"\A---\n(?P<head>.*?)\n---\n", re.DOTALL)


def todo(what: str) -> str:
    """The TODO marker for `what` (one line)."""
    return f"<!-- TODO(writer): {what} -->"


@dataclass(frozen=True)
class Generated:
    """A generated section: `text` is rewritten on every run. `name` is empty for plain generated text (headings, prose)
    that needs no fence of its own."""
    name: str
    text: str


@dataclass(frozen=True)
class Hand:
    """A hand-written region: `seed` is its text until a writer replaces it."""
    name: str
    seed: str


Part = Generated | Hand


class PageError(ValueError):
    """A page whose hand-written regions cannot be read, or that holds a region its template does not name."""


def frontmatter(title: str, description: str, order: int, extra: Sequence[tuple[str, str]] = (),
                label: str | None = None) -> str:
    """Starlight frontmatter: `title`, `description`, `sidebar.order` and, when the sidebar names the page otherwise
    than its title, `sidebar.label`, each string JSON-quoted (valid YAML)."""
    lines = ["---", f"title: {json.dumps(title, ensure_ascii=False)}",
             f"description: {json.dumps(description, ensure_ascii=False)}"]
    lines += [f"{k}: {v}" for k, v in extra]
    lines += ["sidebar:", f"  order: {order}"]
    lines += [f"  label: {json.dumps(label, ensure_ascii=False)}"] if label else []
    lines += ["---", ""]
    return "\n".join(lines)


def hand_regions(text: str) -> dict[str, str]:
    """The hand-written regions of a page, by name, each the text between its fences (without the newline that ends the
    opening fence or the one before the closing fence). Raises PageError on an unclosed, unopened, nested or repeated
    region."""
    out: dict[str, str] = {}
    pos = 0
    while True:
        m = HAND_OPEN.search(text, pos)
        stray = HAND_CLOSE.search(text, pos)
        if m is None:
            if stray is not None:
                raise PageError(f"a closing fence of hand region '{stray.group(1)}' with no opening fence")
            return out
        if stray is not None and stray.start() < m.start():
            raise PageError(f"a closing fence of hand region '{stray.group(1)}' with no opening fence")
        name = m.group(1)
        close = re.compile(rf"^<!-- /hand:{re.escape(name)} -->$", re.MULTILINE).search(text, m.end())
        if close is None:
            raise PageError(f"hand region '{name}' is not closed")
        inner_open = HAND_OPEN.search(text, m.end(), close.start())
        if inner_open is not None:
            raise PageError(f"hand region '{inner_open.group(1)}' opens inside hand region '{name}'")
        if name in out:
            raise PageError(f"hand region '{name}' appears twice")
        body = text[m.end():close.start()]
        out[name] = body[1:-1] if body.startswith("\n") and body.endswith("\n") and len(body) >= 2 else body.strip("\n")
        pos = close.end()


def render(parts: Iterable[Part], existing: str | None = None) -> str:
    """The page `parts` describe, its hand-written regions taken from `existing` (seeded where it has none)."""
    parts = list(parts)
    kept = hand_regions(existing) if existing else {}
    named = {p.name for p in parts if isinstance(p, Hand)}
    orphans = sorted(set(kept) - named)
    if orphans:
        raise PageError(f"the page holds hand region(s) {', '.join(orphans)} that its template no longer names")
    out: list[str] = []
    for p in parts:
        if isinstance(p, Hand):
            body = kept.get(p.name, p.seed).strip("\n")
            out.append(f"<!-- hand:{p.name} -->\n{body}\n<!-- /hand:{p.name} -->\n")
        elif p.name:
            out.append(f"<!-- generated:{p.name} -->\n{p.text.strip(chr(10))}\n<!-- /generated:{p.name} -->\n")
        else:
            out.append(p.text)
    text = "".join(out)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.rstrip("\n") + "\n"


def todo_count(text: str) -> int:
    """The writer's TODO markers on a page."""
    return len(TODO.findall(text))


def hand_text(text: str, name: str) -> str:
    """One hand-written region's text, or '' when the page has none of that name."""
    return hand_regions(text).get(name, "")


def body_of(text: str) -> str:
    """A page without its frontmatter."""
    m = FRONTMATTER.match(text)
    return text[m.end():] if m else text


def md_escape(text: str) -> str:
    """Text a page quotes from data, made safe for Markdown: `<` and `>` as entities (no stray HTML), a `|` escaped (no
    table cell break) and runs of whitespace as one space."""
    return re.sub(r"\s+", " ", text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                  .replace("|", "\\|")).strip()


def drop_note_references(text: str) -> str:
    """`text` without its references to the register's notes (`kb/Work PB4973`, `kb/Work R30`): derived prose (a
    descriptor's title, a change record's reason, a determination's heading) cites them for the maintainers, and the
    published reference has no register to send its reader to. A reference's separator goes with it, and a parenthesis
    left empty goes too."""
    text = re.sub(r"(?:[,;]\s*)?kb/Work [A-Z]*[0-9]+(?:'s [a-z]+)?", "", text)
    text = re.sub(r"\(\s*[,;]\s*", "(", text)
    return re.sub(r"\s*\(\s*\)", "", text)


def write_if_changed(path: Path, text: str) -> bool:
    """Write `text` (LF) to `path` when it differs; whether it wrote."""
    if path.is_file() and path.read_text(encoding="utf-8") == text:
        return False
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")
    return True


def self_test() -> list[str]:
    failures: list[str] = []

    def arm(name: str, got: object, want: object) -> None:
        if got != want:
            failures.append(f"{name}: got {got!r}, wanted {want!r}")

    parts = [Generated("", "# T\n\n"), Hand("purpose", todo("purpose") + "\nNot yet written."),
             Generated("facts", "- one\n"), Hand("examples", "")]
    first = render(parts)
    arm("a seeded page holds its seed", hand_regions(first)["purpose"], todo("purpose") + "\nNot yet written.")
    arm("a seeded page counts its TODO", todo_count(first), 1)
    edited = first.replace(todo("purpose") + "\nNot yet written.", "The writer's text.")
    arm("a writer's text survives a regeneration", render(parts, edited), edited)
    changed = [Generated("", "# T\n\n"), Hand("purpose", "x"), Generated("facts", "- two\n"), Hand("examples", "")]
    again = render(changed, edited)
    arm("the generated text follows the data", "- two" in again and "The writer's text." in again, True)
    arm("a fresh page is its own render", render(parts, first) == first, True)
    stale = first.replace("- one", "- hand edit")
    arm("a hand edit of generated text is stale", render(parts, stale) == stale, False)
    for name, text in (("unclosed", "<!-- hand:a -->\nx\n"), ("unopened", "x\n<!-- /hand:a -->\n"),
                       ("nested", "<!-- hand:a -->\n<!-- hand:b -->\n<!-- /hand:b -->\n<!-- /hand:a -->\n"),
                       ("repeated", "<!-- hand:a -->\n<!-- /hand:a -->\n<!-- hand:a -->\n<!-- /hand:a -->\n")):
        try:
            hand_regions(text)
            failures.append(f"a {name} region is refused: it was read")
        except PageError:
            pass
    try:
        render([Hand("purpose", "")], "<!-- hand:gone -->\nkept\n<!-- /hand:gone -->\n")
        failures.append("an orphaned hand region is refused: it was dropped")
    except PageError:
        pass
    arm("frontmatter quotes its strings", frontmatter('A "b"', "d", 3).splitlines()[1], 'title: "A \\"b\\""')
    arm("escape keeps HTML out", md_escape("a <b> | c\n d"), "a &lt;b&gt; \\| c d")
    arm("body_of drops the frontmatter", body_of("---\ntitle: x\n---\nbody\n"), "body\n")
    arm("a note reference and its separator go", drop_note_references("(a, kb/Work PB1; b)"), "(a; b)")
    arm("a leading note reference leaves no separator", drop_note_references("(kb/Work PB1, kb/Work PB2; row G)"), "(row G)")
    arm("an emptied parenthesis goes", drop_note_references("text (kb/Work R30)."), "text.")
    return failures


def main() -> int:
    if "--self-test" in sys.argv[1:]:
        failures = self_test()
        for f in failures:
            print(f"FAIL  {f}")
        print(f"=== REF PAGES: SELF-TEST {'FAIL' if failures else 'PASS'} ===")
        return 1 if failures else 0
    print(__doc__)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
