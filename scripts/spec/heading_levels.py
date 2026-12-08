#!/usr/bin/env python3
"""The heading levels of the 1985 transcription, derived from the printed Table of Contents (kb/Work PB6057).

THE RULE (owner 2026-11-22: "Shouldn't the PDF Table of Contents provide the correct heading structure?"). The printed
contents (PDF pages 9-15) list every Section, chapter (`6.`) and clause (`6.18 The INSPECT Statement ... VI-94`) with its
folio, and below the clause the number fixes the depth. A Section is level 1, an Appendix level 2, a chapter `n.` level 2, a
clause `n.n` level 3, and each further number one level deeper: a numbered heading's level is its number's depth plus one, at most 6 (Markdown's deepest; the 14 headings of six and seven parts share it).
A numbered title line the printed page sets as a heading is a heading; the running header at the top of a page (the
module and clause names, `Sequential I-O - Input-Output Section`) is no heading.

THE SCOPE is the standard itself, from Section I, and Amendment 1's Section A (the intrinsic function module, set out as
the other modules are), to the part heading of Amendment 2. Amendment 1's addendum and Amendment 2 quote the standard's
clause numbers as change instructions and print their own structure (kb/Work PB6057 Sites).

THE FORMAT TITLE RULE (kb/Work PB6095). A page of general formats prints one centred, bold, underlined title ("GENERAL FORMAT
FOR COBOL VERBS"), and the transcription sets every one of them as a level-2 heading, `## <u>GENERAL FORMAT FOR ...</u>`: no
bold, no bare underlined line, none inside a `<pre>` figure. `check_format_titles` holds each to it. Amendment 1's addendum
(pages 846 and 847) prints its own, bold and not underlined, and is out of the rule's scope as it is out of this module's.

THE BOX MARKING RULE (kb/Work PB6051, fifth pass). A level-2 box is marked `║...║`, and two of its misreadings are held
mechanically by `check_box_markup`: an underline that crosses a box side (a box edge read as an underline, p419-1), and
a figure standing between box-marked lines with no box sides of its own (p240-1).

A heading's level is markup. A citation locator is the number (`citation.ISO_HEADING` reads `#{1,6}`) and the rule catalog
closes a block at any heading, so a level changed here moves no locator and no rule; `check` is the audit that
`verify_publishable.py --edition 1985` runs, and `normalize` is the one function that applies the rule (a one-time repair,
and what the audit's cases plant against).

    python scripts/spec/heading_levels.py            # the audit of specs/ANSI_COBOL_1985.md (its cases: scripts/selftests/spec/heading_levels/)
"""
from __future__ import annotations

import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import citation  # noqa: E402  (THE printed folio of the 1985 structure)
import spec_pdf  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

#: What may open a heading or title line besides its number: a level-2 box side, bold, an underline.
OPENERS = r"(?:║|\*\*|<u>)*"
CLOSERS = r"(?:║|\*\*|</u>)*"
#: A heading line: its hashes, then the line.
HEADING = re.compile(r"^(#{1,6})\s+(.*?)\s*$")
#: A numbered title: `4.4.3 Subscripting Example`, `## 4. <u>TABLE HANDLING</u>`, `║**3.4.1 Function**║`, `2.1A SUBSTANTIVE ...`.
NUMBERED = re.compile(rf"^({OPENERS})(\d+(?:\.\d+)*)([A-Z]?)(\.?)\s+(\S.*?)\s*$")
#: A section or an appendix title (heading text, markup before it dropped).
SECTION = re.compile(rf"^{OPENERS}SECTION ([IVX]+|A):\s")
APPENDIX = re.compile(rf"^{OPENERS}APPENDIX [A-F]:\s")
#: A plain line that is a clause title: a number of at least two parts and a short capitalised title with no sentence end.
PLAIN_TITLE = re.compile(rf"^{OPENERS}\d+(?:\.\d+)+[A-Z]?\s+[A-Z][A-Za-z0-9 ,/:().'-]{{2,95}}{CLOSERS}$")
#: The unnumbered headings the printed pages set without an underline: page 21's title block, the index's title.
TITLE_BLOCK = re.compile(r"^(?:American National Standard for Information Systems|Programming Language – COBOL|INDEX$)")
FIRST_AMENDMENT = "# AMENDMENT 1:"
SECOND_AMENDMENT = "# AMENDMENT 2:"
SECTION_A = "# SECTION A:"
#: The first PDF page of Section I: the contents (PDF pages 9-15) and the front matter before it hold no heading to level.
BODY_FROM_PAGE = 21
FOLIO = citation.FOLIO_85
MAX_LEVEL = 6


#: The contents entries whose title differs from the heading the body prints, each read on the rendered page (PDF page
#: given): the standard's own contents and its body disagree, and the transcription keeps each as printed.
PRINTED_DIFFERENTLY: dict[tuple[str, str], str] = {
    ("XI", "1."): "page 553 prints `INTRODUCTION OF THE SORT-MERGE MODULE`, the contents `Introduction to the Sort-Merge Module`",
    ("XIII", "4.8"): "page 654 prints `THE USE AFTER STANDARD EXCEPTION PROCEDURE STATEMENT`, the contents `The USE AFTER "
                     "EXCEPTION/ERROR PROCEDURE Statement`",
}


def depth(number: str) -> int:
    return number.count(".") + 1


def level_of(text: str) -> int | None:
    """The level the printed structure gives the heading `text` (its hashes dropped), or None when it is none of the
    structured kinds: a Section 1, an Appendix 2, a numbered title its number's depth plus one."""
    if SECTION.match(text):
        return 1
    if APPENDIX.match(text):
        return 2
    m = NUMBERED.match(text)
    return min(depth(m.group(2)) + 1, MAX_LEVEL) if m else None


def body_region(lines: list[str]) -> tuple[int, int]:
    """The 0-based [first, last) lines in scope: Section I's page to Amendment 2's part heading."""
    first = next(i for i, line in enumerate(lines) if line == f"## Page {BODY_FROM_PAGE}")
    last = next((i for i, line in enumerate(lines) if line.startswith(SECOND_AMENDMENT)), len(lines))
    return first, last


def change_pages(lines: list[str]) -> tuple[int, int]:
    """The 0-based [first, last) lines of Amendment 1 before its Section A: the addendum's change instructions and the
    standard's clauses they quote, out of scope."""
    start = next((i for i, line in enumerate(lines) if line.startswith(FIRST_AMENDMENT)), None)
    if start is None:
        return 0, 0
    return start, next(i for i, line in enumerate(lines) if line.startswith(SECTION_A))


def walk(lines: list[str], first: int, last: int):
    """Yield (index, page, kind, line) for every line of [first, last) outside a fence, a figure and a table, its kind
    `heading`, `plain` (a numbered title line that is no heading) or `other`."""
    page, fence, figure = 0, False, False
    skip = change_pages(lines)
    for i in range(first, last):
        line = lines[i]
        if (m := spec_pdf.PAGE_HEADING.match(line)) is not None:
            page = int(m.group(1))
            continue
        if skip[0] <= i < skip[1]:
            continue
        if line.lstrip().startswith("```"):
            fence = not fence
        if "<pre" in line:
            figure = True
        if fence or figure or line.startswith(("|", ">")):
            if "</pre>" in line:
                figure = False
            continue
        if HEADING.match(line):
            yield i, page, "heading", line
        elif PLAIN_TITLE.match(line) and not line.rstrip().endswith((".", ",", ";")):
            yield i, page, "plain", line
        else:
            yield i, page, "other", line


def canonical(line: str) -> str | None:
    """`line` as the rule writes it, or None when it is as written or no structured line. A heading takes its level; a
    plain numbered title becomes a heading; the boxed side, bold and underline stay where the page prints them."""
    if (h := HEADING.match(line)) is not None:
        text = h.group(2)
    elif PLAIN_TITLE.match(line):
        text = line
    else:
        return None
    level = level_of(text)
    if level is None:
        return None
    return "#" * level + " " + text


def normalize(text: str) -> tuple[str, list[tuple[int, int, str, str]]]:
    """`text` with every structured line of the standard at its derived level, and the changes as (line, page, was, now)."""
    lines = text.split("\n")
    first, last = body_region(lines)
    changes = []
    for i, page, kind, line in walk(lines, first, last):
        if kind == "other":
            continue
        now = canonical(line)
        if now is not None and now != line:
            changes.append((i + 1, page, line, now))
            lines[i] = now
    return "\n".join(lines), changes


def folios(lines: list[str], first: int, last: int) -> dict[int, set[str]]:
    """The printed folios of each page of the standard, by PDF page (a reconstructed page holds more than one)."""
    out, page = {}, 0
    for i in range(first, last):
        if (m := spec_pdf.PAGE_HEADING.match(lines[i])) is not None:
            page = int(m.group(1))
        elif (f := FOLIO.match(lines[i])) is not None:
            out.setdefault(page, set()).add(f.group(1))
    return out


def plain_title(text: str) -> str:
    """A title as the contents and the body both print it, compared case-folded without its markup."""
    t = re.sub(r"\.{2,}.*$", "", text)
    t = re.sub(r"[║*]|</?u>", "", t)
    return re.sub(r"\s+", " ", t).strip().rstrip(".").casefold()


def contents(lines: list[str]) -> list[tuple[str, str, str, str]]:
    """The printed contents (PDF pages 9-15): (section, number, title, folio) for each Section, chapter and clause entry,
    `section` the roman number of the Section it falls under, `number` empty for a Section itself, `folio` empty when the
    entry prints none."""
    first = next(i for i, line in enumerate(lines) if line == "## Page 9")
    last = next(i for i, line in enumerate(lines) if line == f"## Page {BODY_FROM_PAGE}")
    rows, section = [], ""
    for line in lines[first:last]:
        if (s := re.match(rf"^{OPENERS}SECTION ([IVX]+):\s*(.*?)(?:</u>)?(?:\s*\.{{3,}}.*?\|\s*(\S+)\s*\|)?\s*$", line)) \
                or (s := re.match(rf"^\|\s*{OPENERS}SECTION ([IVX]+):\s*(.*?)</u>\s*\.*\s*\|\s*(\S+)\s*\|\s*$", line)):
            section = s.group(1)
            rows.append((section, "", s.group(2).strip(), s.group(3) or ""))
        elif (c := re.match(r"^Chapter (\d+):\s+(.*?)\s*$", line)) is not None:
            if not c.group(2).endswith("(Continued)"):  # the printed page-break repeat of a chapter's own line
                rows.append((section, c.group(1) + ".", c.group(2), ""))
        elif (c := re.match(r"^\|\s*Chapter (\d+):\s*\|?\s*(.*?)\s*\.{2,}\s*\|\s*(\S+)\s*\|\s*$", line)) is not None:
            rows.append((section, c.group(1) + ".", c.group(2), c.group(3)))
        elif re.match(r"^<u>SECTION [A-Z]:", line):
            section = ""  # an amendment's Section A: its entries are outside the standard (module docstring)
        elif (c := re.match(r"^\|\s*(\d+(?:\.\d+)*\.?)\s*\|\s*(.*?)\s*\.{2,}\s*\|\s*(\S+)\s*\|\s*$", line)) is not None:
            rows.append((section, c.group(1), c.group(2), c.group(3)))
    return rows


def heads_as(heading: str, number: str, title: str) -> bool:
    """Whether the heading text is the contents entry (`number`, `title`): the same title, and the same number where the
    body numbers it (the summary tables of Section I Chapters 2 and 3 are titled in print, not numbered)."""
    m = NUMBERED.match(heading)
    if m is None:
        return plain_title(heading) == plain_title(title)
    return m.group(2) + m.group(3) == number.rstrip(".") and plain_title(m.group(5)) == plain_title(title)


#: A line that is a general-format page title, whatever markup it carries: hashes, a box side, bold, an underline.
FORMAT_TITLE = re.compile(r"^\s*(?:#+\s+)?(?:║|\*\*|<u>)*GENERAL FORMAT FOR\b")
#: THE form a general-format page title takes (kb/Work PB6095): a level-2 heading, underlined, nothing else on the line.
FORMAT_TITLE_FORM = re.compile(r"^## <u>GENERAL FORMAT FOR [^<*║]+</u>$")
#: A line that is a summary-of-elements table title (pages 31 to 83), whatever markup it carries.
SUMMARY_TITLE = re.compile(r"^\s*(?:#+\s+)?(?:║|\*\*|<u>)*SUMMARY OF ELEMENTS IN\b")
#: THE form a summary-of-elements table title takes (kb/Work PB6051): the page prints it as the table's own title, repeated
#: on every page of the table and never a node of the document's tree, so it is one underlined line and no heading.
SUMMARY_TITLE_FORM = re.compile(r"^<u>SUMMARY OF ELEMENTS IN [^<*║#]+</u>$")
#: A line that is a summary-of-differences table title (Section XVII, pages 725 to 748), whatever markup it carries.
DIFFERENCES_TITLE = re.compile(r"^\s*(?:#+\s+)?(?:║|\*\*|<u>)*SUMMARY OF DIFFERENCES IN\b")
#: THE form a summary-of-differences table title takes (kb/Work PB6051, fourth pass p737-1): like the summary-of-elements
#: titles, the page prints it as the table's own title repeated on every page of the table, so one underlined line and no
#: heading.
DIFFERENCES_TITLE_FORM = re.compile(r"^<u>SUMMARY OF DIFFERENCES IN [^<*║#]+</u>$")
#: Each repeated page title of the standard and its one form: (detector, form, what it is, the form as a failure names it).
TITLE_FORMS = ((FORMAT_TITLE, FORMAT_TITLE_FORM, "a general-format page title", "`## <u>GENERAL FORMAT FOR ...</u>`"),
               (SUMMARY_TITLE, SUMMARY_TITLE_FORM, "a summary-of-elements table title",
                "`<u>SUMMARY OF ELEMENTS IN ...</u>` (no heading)"),
               (DIFFERENCES_TITLE, DIFFERENCES_TITLE_FORM, "a summary-of-differences table title",
                "`<u>SUMMARY OF DIFFERENCES IN ...</u>` (no heading)"))


def check_format_titles(lines: list[str], first: int, last: int) -> list[str]:
    """Every repeated page title of the standard (`TITLE_FORMS`: the general-format titles, kb/Work PB6095, and the
    summary-of-elements and summary-of-differences table titles, kb/Work PB6051) stands in its one form on a line of its own: found anywhere, a `<pre>`
    figure included (Amendment 1's addendum, and the quoting notes and tables, out of scope)."""
    failures: list[str] = []
    page = 0
    skip = change_pages(lines)
    for i in range(first, last):
        line = lines[i]
        if (m := spec_pdf.PAGE_HEADING.match(line)) is not None:
            page = int(m.group(1))
        elif skip[0] <= i < skip[1] or line.startswith((">", "|")):
            continue
        else:
            for detect, form, what, shown in TITLE_FORMS:
                if detect.match(line) and not form.match(line):
                    failures.append(f"line {i + 1} (page {page}): {what} that is not {shown} on a line of its own: "
                                    f"{line.strip()[:70]!r}")
    return failures


#: The marks of a drawn flowchart (an arrowhead): a drawing inside a level-2 box carries no box sides of its own, they stand
#: on its prose and its caption (pages 346 to 351 and 358, kb/Work PB6051 p351-1).
DRAWING_MARKS = frozenset("▼▲►◄")
#: The tokens whose nesting `check_box_markup` reads: an underline's ends and a level-2 box side.
UNDERLINE_OR_SIDE = re.compile(r"</?u>|║")
CODE_SPAN = re.compile(r"`[^`\n]*`")
#: The lines of text a figure's neighbour across a page break is read from: the other page's running head and its first
#: line of body (the page's last line of body and the one above it, going back).
BREAK_REACH = 2


def box_marked(line: str) -> bool:
    """A line of text inside a level-2 box: its box side opens the line (after a heading's hashes), as a boxed paragraph,
    heading or caption is marked `║...║`. A box that opens inside a line (`... page VI-68, ║The CORRESPONDING Phrase.)║`,
    page 367) boxes words of that line only and encloses no figure beside it."""
    return re.sub(r"^\s*(?:#{1,6}\s+)?", "", line).startswith("║")


def check_box_markup(lines: list[str], first: int, last: int) -> list[str]:
    """The level-2 box marking (kb/Work PB6051, fifth pass p419-1, p240-1) agrees with its neighbours:
    - an underline opens and closes on one side of a box side: a `<u>` opened outside a `║...║` span and closed inside it
      (or the reverse) is a box edge read as an underline, the claim p419-1 found;
    - a `<pre>` figure that stands between two box-marked prose lines (`box_marked`: the nearest line of text before it
      and after it) carries box sides of its own (`║`, `╔`, `╚`), as page 237's boxed format does: the claim p240-1 found.
      A drawn flowchart (`DRAWING_MARKS`) is exempt. A figure that ends its page (its neighbour after is the folio) or
      opens it (its neighbour before is the page's running head) has its neighbour across the page break
      (`BREAK_REACH`): the box a page break interrupts goes on round the figure on the other page (kb/Work PB6135's
      third class check, the boxed figure that ends its page)."""
    failures: list[str] = []
    page, figure_from = 0, None
    skip = change_pages(lines)

    def body_line(i: int, step: int) -> int:
        """The index of the nearest line from i in direction step that is page text: not blank, not a correction note."""
        while 0 <= i < len(lines) and (not lines[i].strip() or lines[i].lstrip().startswith("> ⚠")):
            i += step
        return i

    def prose(i: int, step: int) -> str:
        """The neighbour of a figure in direction step: the nearest line of page text; across a page break when the
        nearest is page furniture (the folio after, or the page heading and running head before), the box-marked one
        of the other page's first (or last) `BREAK_REACH` lines of text, if any."""
        i = body_line(i, step)
        if not 0 <= i < len(lines):
            return ""
        at_break = (step > 0 and (FOLIO.match(lines[i].strip()) or spec_pdf.PAGE_HEADING.match(lines[i]))) or \
                   (step < 0 and (spec_pdf.PAGE_HEADING.match(lines[i]) or
                                  (not box_marked(lines[i]) and  # the page's running head, which no box encloses
                                   spec_pdf.PAGE_HEADING.match(lines[body_line(i - 1, -1)] if i > 0 else ""))))
        if not at_break:
            return lines[i]
        while 0 <= i < len(lines) and not spec_pdf.PAGE_HEADING.match(lines[i]):
            i += step
        if step < 0:
            i = body_line(i - 1, -1)
            if 0 <= i < len(lines) and FOLIO.match(lines[i].strip()):
                i -= 1
        else:
            i += 1
        near = []
        while 0 <= i < len(lines) and len(near) < BREAK_REACH and not spec_pdf.PAGE_HEADING.match(lines[i]):
            i = body_line(i, step)
            if 0 <= i < len(lines) and not spec_pdf.PAGE_HEADING.match(lines[i]):
                near.append(lines[i])
                i += step
        return next((n for n in near if box_marked(n)), near[0] if near else "")

    for i in range(first, last):
        line = lines[i]
        if (m := spec_pdf.PAGE_HEADING.match(line)) is not None:
            page = int(m.group(1))
            continue
        if skip[0] <= i < skip[1]:
            continue
        if line.startswith("<pre"):
            figure_from = i
        if figure_from is None:
            boxed, opened = False, None
            for t in UNDERLINE_OR_SIDE.finditer(CODE_SPAN.sub("", line)):
                if t.group() == "║":
                    boxed = not boxed
                elif t.group() == "<u>":
                    opened = boxed
                elif opened is not None:
                    if opened != boxed:
                        failures.append(f"line {i + 1} (page {page}): an underline crosses a level-2 box side (opened "
                                        f"{'inside' if opened else 'outside'} the box, closed "
                                        f"{'inside' if boxed else 'outside'}): {line[max(0, t.start() - 60):t.end()]!r}")
                    opened = None
        if line.startswith("</pre>") and figure_from is not None:
            body = lines[figure_from + 1:i]
            before, after = prose(figure_from - 1, -1), prose(i + 1, 1)
            if (box_marked(before) and box_marked(after) and not spec_pdf.PAGE_HEADING.match(after)
                    and not any(set(row) & (set("║╔╚") | DRAWING_MARKS) for row in body)):
                failures.append(f"line {figure_from + 1} (page {page}): a figure between two box-marked lines carries no "
                                f"box sides of its own: {(body or [''])[0].strip()[:60]!r}")
            figure_from = None
    return failures


def check(text: str) -> list[str]:
    """The audit (kb/Work PB6057): every numbered heading of the standard at its number's depth plus one, no numbered title
    line left as plain text, no running header promoted to a heading, each Section heading once and on its first page,
    every contents entry a heading of its level, on the page its folio names, every general-format page title
    in its one form (`check_format_titles`), and the level-2 box marking agreeing with its neighbours (`check_box_markup`)."""
    failures: list[str] = []
    lines = text.split("\n")
    first, last = body_region(lines)
    page_folio = folios(lines, first, last)
    failures += check_format_titles(lines, first, last)
    failures += check_box_markup(lines, first, last)
    heads: list[tuple[int, int, str, str, int]] = []  # (line, page, section, text, level)
    section = ""
    for i, page, kind, line in walk(lines, first, last):
        if kind == "plain":
            failures.append(f"line {i + 1} (page {page}): a numbered title left as plain text: {line[:70]!r}")
        elif kind == "heading":
            h = HEADING.match(line)
            text_, level = h.group(2), len(h.group(1))
            want = level_of(text_)
            if (s := SECTION.match(text_)) is not None:
                section = s.group(1)
                if section != "A" and f"{section}-1" not in page_folio.get(page, set()):
                    failures.append(f"line {i + 1} (page {page}): the heading of Section {section} is on page {page} "
                                    f"(folios {sorted(page_folio.get(page, set()))}), not on its first page, folio {section}-1")
            if want is None:
                if not re.search(r"<u>", text_) and not TITLE_BLOCK.match(text_):
                    failures.append(f"line {i + 1} (page {page}): a running header or title set as a heading: {line[:70]!r}")
            elif want != level:
                failures.append(f"line {i + 1} (page {page}): {line[:60]!r} is at level {level}, its number's depth gives {want}")
            heads.append((i + 1, page, section, text_, level))
    titled: dict[str, set[str]] = {}  # folio -> the underlined titles a page of it prints, heading or not
    page = 0
    for i in range(first, last):
        if (m := spec_pdf.PAGE_HEADING.match(lines[i])) is not None:
            page = int(m.group(1))
        elif (t := re.match(r"^(?:#+\s+)?<u>(.+)</u>\s*$", lines[i])) is not None and page in page_folio:
            for f in page_folio[page]:
                titled.setdefault(f, set()).add(plain_title(t.group(1)))
    seen_sections = [h for h in heads if SECTION.match(h[3])]
    names = [SECTION.match(h[3]).group(1) for h in seen_sections]
    for name in sorted(set(names)):
        if names.count(name) > 1:
            failures.append(f"Section {name} is headed {names.count(name)} times")
    for sec, number, title, folio in contents(lines):
        if not number or not sec or (sec, number) in PRINTED_DIFFERENTLY:
            continue
        hit = [h for h in heads if h[2] == sec and heads_as(h[3], number, title)]
        label = f"contents entry {sec}.{number} {title}"
        if not hit and folio and plain_title(title) in titled.get(folio, set()):
            continue  # a summary table the standard titles in print and does not number (Section I chapters 2 and 3)
        if not hit:
            failures.append(f"{label}: no heading of that number and title in Section {sec}")
        elif folio and not any(folio in page_folio.get(h[1], {folio}) for h in hit) \
                and plain_title(title) not in titled.get(folio, set()):
            failures.append(f"{label}: the heading is on page {hit[0][1]} (folios {sorted(page_folio.get(hit[0][1], set()))}), the contents print {folio}")
    return failures


def main() -> int:
    text = spec_pdf.markdown(1985).read_text(encoding="utf-8")
    failures = check(text)
    print("\n".join(f"  x {f}" for f in failures[:60]) or "  ok every heading of the 1985 standard at its derived level")
    print(f"=== HEADING LEVELS: {'RED' if failures else 'GREEN'} ({len(failures)} finding(s))")
    return 1 if failures else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
