#!/usr/bin/env python3
"""comment_history.py - code comments and docs carry no change history (kb/Work PB6973, the owner's rule; CLAUDE.md rule 6).

A comment, docstring or doc paragraph says what the code does now and why: the spec clause, the rule it enforces (with at most a pointer
to the decision or adjudication note that sets it) and the failure it guards against, in the present tense. History (dates,
wave and run numbers, review round ids, past-tense phrasing, and ids of defect or analysis notes) belongs in DEVLOG/ and kb/Work.

    python scripts/comment_history.py scan [PATH ...]        every violation, file:line: what (exit 1 when any)
    python scripts/comment_history.py count [PATH ...]       violations per file, worst first
    python scripts/comment_history.py same REF [PATH ...]    each changed file differs from REF in comments only (exit 1 if not)
    python scripts/comment_history.py added [--rev REV] [--base BASE] [PATH ...]
                                                             the violations on the comment lines REV adds or changes since its
                                                             merge-base with BASE (defaults HEAD, origin/main); exit 1 when any
    python scripts/comment_history.py strip [PATH ...]       remove parenthetical id lists from comments, comment-only

PATHs default to scripts/, src/, tests/ and the prose roots (docs/, PROMPT.md, CLAUDE.md, .claude/skills, .claude/agents). Files: .py,
.cs, .ps1, .psm1, .js, .sh and .md (every line of a .md file is prose and is scanned; a .md file has no code, so `same` skips it).
docs/rearchitecture/evidence (recorded runs) and docs/conformance/8 (signed derivation records, keyed by their signing date) are
history by definition and are not scanned; DEVLOG/ and kb/Work/ are registers, outside every root."""
from __future__ import annotations

import ast
import functools
import io
import pathlib
import re
import subprocess
import sys
import tokenize

REPO = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "scripts"))
sys.path.insert(0, str(REPO / "scripts" / "spec"))
import csharp_lexer  # noqa: E402
import spec_pdf  # noqa: E402  (scripts/spec: the one edition table)
from standard_streams import ensure_utf8  # noqa: E402

SUFFIXES = {".py", ".cs", ".ps1", ".psm1", ".js", ".sh", ".md"}
PROSE_ROOTS = ("docs", "PROMPT.md", "CLAUDE.md", ".claude/skills", ".claude/agents")
DEFAULT_ROOTS = ("scripts", "src", "tests", *PROSE_ROOTS)
#: the owner-rules table (its Also column points at defect notes by design), recorded runs, scouting notes, findings and signed derivation records (the dates are their signature keys): dated by nature, never prose that describes the current compiler
RECORD_DIRS = ("docs/rearchitecture/evidence", "docs/conformance/8", "docs/rearchitecture/PHASE-11-scout-notes.md",
               "docs/rearchitecture/PHASE-13-remaining-waves-scout.md", "docs/OWNER_RULES.md",
               "docs/rearchitecture/pb66-extfloat-design-draft-2026-08-09.md")
RULE_KINDS = {"decision", "adjudication"}

PATTERNS = (
    ("date", re.compile(r"\b20\d\d-[01]\d-[0-3]\d\b")),
    ("wave/run number", re.compile(r"\b(?:wave|run|train|gate run)s? \d{6,}", re.I)),
    ("review round id", re.compile(r"\b(?:review )?R\d+-\d+\b")),
    ("past tense of the code", re.compile(r"\b(?:used to|no longer(?! than\b)|until PB\d+|before PB\d+|since PB\d+)\b", re.I)),
)
NOTE_ID = re.compile(r"\bPB(\d{2,5})\b")
PAST = "past tense of the code"
#: the standards' own text: a comment that quotes it keeps its words verbatim, so its past tense is never history
SPECS = tuple(spec_pdf.markdown(edition) for edition in sorted(spec_pdf.EDITIONS))
QUOTE_WORDS = 5
COMMENT_MARKER = re.compile(r"^(?:#:?|///?|/\*+|\*/?)$")


def _norm(s: str) -> str:
    """Words only: quotation marks (an escaped one in a JSON cell included) and XML documentation tags (`<i>`, `</c>`) are not the
    standard's text."""
    return re.sub(r"\s+", " ", re.sub(r"\\\"|[\"“”'’`]|</?[A-Za-z]+>", "", s)).strip().lower()


@functools.cache
def spec_text() -> str:
    """Every edition's transcription, normalized for a verbatim search; a missing one stops the scan."""
    missing = [str(p) for p in SPECS if not p.is_file()]
    if missing:
        raise SystemExit("comment_history: no spec transcription at " + ", ".join(missing))
    return _norm(" ".join(p.read_text(encoding="utf-8") for p in SPECS))


def quotes_the_standard(line: str, m: re.Match, quoted: bool) -> bool:
    """The match sits inside a quotation (`quoted`: inside quotation marks, which may open on an earlier line of the same
    comment) and inside a run of QUOTE_WORDS or more words that a standard prints verbatim. Both are required: a run
    the standard happens to contain, written outside quotation marks, is the comment's own sentence."""
    if not quoted:
        return False
    words = [w for w in line.split() if not COMMENT_MARKER.match(w)]
    at = len([w for w in line[:m.start()].split() if not COMMENT_MARKER.match(w)])
    span = len(m.group(0).split())
    for lo in range(max(0, at + span - QUOTE_WORDS), at + 1):
        hi = lo + QUOTE_WORDS
        if hi <= len(words) and (run := _norm(" ".join(words[lo:hi])).rstrip(",;:.)]")) and run in spec_text():
            return True
    return False


#: the marks that open and close a quotation in a comment: the straight double quote and the curly pair
QUOTE_MARKS = re.compile('["\u201c\u201d`]')
#: a JSON cell of a .md file writes its quotations with an escaped quote and its own structure with plain ones
ESCAPED_QUOTE = re.compile(r'\\"')


def quote_count(line: str, upto: int | None = None) -> int:
    """The quotation marks in `line[:upto]`: only the escaped ones when the line holds any (a JSON cell's own quotes are no
    quotation)."""
    marks = ESCAPED_QUOTE if ESCAPED_QUOTE.search(line) else QUOTE_MARKS
    return len(marks.findall(line if upto is None else line[:upto]))


@functools.cache
def note_kind(note: str) -> str:
    """`kind:` of kb/Work/<note>.md, or "missing"."""
    p = REPO / "kb" / "Work" / f"{note}.md"
    if not p.is_file():
        return "missing"
    m = re.search(r"^kind:\s*(\S+)", p.read_text(encoding="utf-8", errors="replace"), re.M)
    return m.group(1) if m else "missing"


def comment_lines(path: pathlib.Path, text: str) -> list[tuple[int, str]]:
    """(line number, text) of every comment and docstring line of the file."""
    out: list[tuple[int, str]] = []
    if path.suffix == ".py":
        try:
            for tok in tokenize.generate_tokens(io.StringIO(text).readline):
                if tok.type == tokenize.COMMENT:
                    out.append((tok.start[0], tok.string))
            tree = ast.parse(text)
        except (SyntaxError, tokenize.TokenError):
            return out
        for node in ast.walk(tree):
            if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)) and node.body:
                first = node.body[0]
                if isinstance(first, ast.Expr) and isinstance(first.value, ast.Constant) and isinstance(first.value.value, str):
                    for k, line in enumerate(first.value.value.splitlines()):
                        out.append((first.lineno + k, line))
        return out
    if path.suffix == ".cs":
        kinds = csharp_lexer.lex(text).kinds
        lines = text.split("\n")
        pos = 0
        for n, line in enumerate(lines, 1):
            span = kinds[pos:pos + len(line)]
            if csharp_lexer.COMMENT in span:
                out.append((n, "".join(ch for ch, k in zip(line, span) if k == csharp_lexer.COMMENT)))
            pos += len(line) + 1
        return out
    if path.suffix == ".md":
        return list(enumerate(text.split("\n"), 1))
    in_block = False
    for n, line in enumerate(text.split("\n"), 1):
        s = line.strip()
        if path.suffix in (".ps1", ".psm1"):
            if "<#" in s:
                in_block = True
            if in_block or s.startswith("#"):
                out.append((n, s))
            if "#>" in s:
                in_block = False
        elif path.suffix == ".js":
            if s.startswith("//") or s.startswith("/*") or s.startswith("*"):
                out.append((n, s))
        elif s.startswith("#"):
            out.append((n, s))
    return out


def violations(path: pathlib.Path, text: str | None = None) -> list[tuple[int, str, str]]:
    """(line, what, the matched text) of every history mark in the file's comments; `text` is the file's content when it
    is not the working copy's (a committed revision)."""
    if text is None:
        try:
            text = path.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            return []
    found = []
    open_quote, last = False, None
    for n, line in comment_lines(path, text):
        if last is None or n != last + 1:
            open_quote = False  # a quotation does not run across code or a blank line
        last = n
        for what, rx in PATTERNS:
            for m in rx.finditer(line):
                quoted = open_quote ^ (quote_count(line, m.start()) % 2 == 1)
                if not (what == PAST and quotes_the_standard(line, m, quoted)):
                    found.append((n, what, m.group(0)))
        open_quote ^= quote_count(line) % 2 == 1
        for m in NOTE_ID.finditer(line):
            kind = note_kind(f"PB{m.group(1)}")
            if kind not in RULE_KINDS:
                found.append((n, f"id of a {kind} note", m.group(0)))
    return found


GENERATED_MARK = re.compile(r"auto-generated|<generated|generated by|\(generated\)|do not edit", re.I)


def generated(p: pathlib.Path) -> bool:
    """A generated source: its generator owns its comments (a drift test compares it with the generator's output), so the
    rule is applied to the generator, never to its output."""
    if p.name.endswith((".g.cs", ".Designer.cs")) or ".generated." in p.name:
        return True
    with p.open(encoding="utf-8", errors="replace") as fh:
        return bool(GENERATED_MARK.search("".join(fh.readline() for _ in range(5))))


def record(p: pathlib.Path) -> bool:
    """A recorded run (RECORD_DIRS): history by definition, so the rule is not applied to it."""
    rel = p.relative_to(REPO).as_posix() if p.is_absolute() else p.as_posix()
    return any(rel == d or rel.startswith(d + "/") for d in RECORD_DIRS)


def files(paths: list[str]) -> list[pathlib.Path]:
    roots = [REPO / p for p in (paths or DEFAULT_ROOTS)]
    missing = [str(r) for r in roots if not r.exists()]
    if missing:
        # a path that names nothing would scan as zero marks, a false GREEN
        raise SystemExit("comment_history: no such path: " + ", ".join(repr(m) for m in missing))
    out = []
    for r in roots:
        cands = [r] if r.is_file() else r.rglob("*")
        out += [p for p in cands if p.is_file() and p.suffix in SUFFIXES
                and not any(part in ("bin", "obj", "node_modules", "__pycache__") for part in p.parts)
                and not record(p) and not generated(p)]
    return sorted(set(out))


def code_only(path: pathlib.Path, text: str) -> str:
    """The file with its comments and docstrings removed and whitespace collapsed: what must not change."""
    if path.suffix == ".py":
        tree = ast.parse(text)
        for node in ast.walk(tree):
            if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)) and node.body:
                first = node.body[0]
                if isinstance(first, ast.Expr) and isinstance(first.value, ast.Constant) and isinstance(first.value.value, str):
                    node.body = node.body[1:] or [ast.Pass()]
        return ast.dump(tree, include_attributes=False)
    if path.suffix == ".cs":
        kinds = csharp_lexer.lex(text).kinds
        kept = "".join(" " if k == csharp_lexer.COMMENT else ch for ch, k in zip(text, kinds))
        return " ".join(kept.split())
    if path.suffix in (".ps1", ".psm1"):
        return _powershell_code(text)
    if path.suffix == ".sh":
        return _shell_code(text)
    raise ValueError(f"{path.name}: no independent reading of a {path.suffix} file's code; edit its comments by hand")


#: PowerShell's own tokenizer: every token but the comments, one per line (independent of `comment_lines`, which only
#: finds the comments to scan, so a here-string line starting with `#` is code here and a rewrite of it is caught)
_PS_TOKENS = ("$e=$null;$t=$null;[void][System.Management.Automation.Language.Parser]::ParseInput([Console]::In.ReadToEnd(),"
              "[ref]$t,[ref]$e);$t|?{$_.Kind -ne 'Comment'}|%{$_.Text}")


def _powershell_code(text: str) -> str:
    out = subprocess.run(["pwsh", "-NoProfile", "-NonInteractive", "-Command", _PS_TOKENS], input=text,
                         capture_output=True, text=True, encoding="utf-8", check=True).stdout
    return " ".join(out.split())


_HEREDOC = re.compile(r"<<-?\s*['\"]?(\w+)['\"]?")


def _shell_code(text: str) -> str:
    """A shell script without its whole-line comments, a heredoc's body kept whole (its `#` lines are data)."""
    kept, end = [], None
    for line in text.split("\n"):
        if end is not None:
            kept.append(line)
            if line.strip() == end:
                end = None
            continue
        if line.lstrip().startswith("#") and not line.startswith("#!"):
            continue
        kept.append(line)
        if m := _HEREDOC.search(line):
            end = m.group(1)
    return " ".join(" ".join(kept).split())


#: the files `strip` edits: those whose code `code_only` reads with a real parser or lexer
STRIP_SUFFIXES = {".py", ".cs", ".ps1", ".psm1", ".md"}


def same(ref: str, paths: list[str]) -> int:
    changed = subprocess.run(["git", "diff", "--name-only", ref, "--", *(paths or DEFAULT_ROOTS)], cwd=REPO,
                             capture_output=True, text=True, check=True).stdout.split()
    bad = 0
    for name in changed:
        p = REPO / name
        if p.suffix not in SUFFIXES or p.suffix == ".md":
            continue
        if not p.exists():
            print(f"DELETED {name}: a comment sweep deletes no file"); bad += 1; continue
        old = subprocess.run(["git", "show", f"{ref}:{name}"], cwd=REPO, capture_output=True, text=True, encoding="utf-8")
        if old.returncode != 0:
            print(f"ADDED {name}: a comment sweep adds no file"); bad += 1; continue
        try:
            if code_only(p, old.stdout) != code_only(p, p.read_text(encoding="utf-8")):
                print(f"CODE CHANGED {name}"); bad += 1
        except (SyntaxError, ValueError, subprocess.CalledProcessError) as e:
            print(f"UNPARSABLE {name}: {e}"); bad += 1
    print(f"=== COMMENT-ONLY: {'GREEN' if not bad else 'RED'} — {len(changed)} changed file(s) vs {ref}, {bad} not comment-only ===")
    return 1 if bad else 0


_ITEM = r"(?:kb/Work )?(?:PB\d{2,5}|R\d+-\d+|wave \d+)"
STRANDED = re.compile(r"^(?P<lead>\s*(?:(?:#:|#|///|//|\*)\s*)?)(?P<p>[.,;:])(?:[ \t]|$)(?P<rest>.*)$")
POINTER_LIST = re.compile(r" ?\(" + _ITEM + r"(?:(?:, ?| and |; ?)" + _ITEM + r")*\)")


def _pointer_list(m: re.Match[str]) -> str:
    """A parenthetical made only of note ids, review round ids and wave numbers: kept as its first rule note, else gone."""
    rule = next((f"PB{i}" for i in re.findall(r"PB(\d{2,5})", m.group(0)) if note_kind(f"PB{i}") in RULE_KINDS), None)
    return f" (kb/Work {rule})" if rule else ""


_TOKEN = r"(?:kb/Work )?(?:PB\d{2,5}(?:[/-]\d{2,5})*|R\d+-\d+)"
_RUN = _TOKEN + r"(?:(?: ?[,;/+·] ?| and | or )(?:and )?" + _TOKEN + r")*"
#: a prose line's pointer to a note, in the three places a pointer sits: a whole parenthesis, the tail of a parenthesis or
#: sentence clause after its separator, and the head of a parenthesis before its separator
DOC_WHOLE = re.compile(r" ?[(\[]{1,3}(?:see |cf\. )?(?P<run>" + _RUN + r")[:.]?[)\]]{1,3}")
DOC_TAIL = re.compile(r"[,;] ?(?:see |cf\. )?(?P<run>" + _RUN + r")(?=[:.,;)\]]|$)")
DOC_HEAD = re.compile(r"(?<=\()(?P<run>" + _RUN + r")[,;:] (?=\S)")
#: an owner decision's date: the decision stays, the date goes
DOC_OWNER_DATE = re.compile(r"\b(owner(?: decision)?),? \d{4}-\d\d-\d\d\b")
CELL_LEAD_SPACE = re.compile(r'(?<=, ") (?=\S)|(?<=\| ) (?=\S)')
DOC_DATED_PARENTHESIS = re.compile(r" ?\((?:(?:owner|DEVLOG \d+),? ?)?\d{4}-\d\d-\d\d(?:[/–-]\d\d)*\)")


def _doc_run(m: re.Match[str]) -> str:
    """The run of ids of a pointer: only its rule notes stay (decision or adjudication), the lead of the match kept for them."""
    rule = [f"PB{i}" for i in re.findall(r"PB(\d{2,5})", m.group("run")) if note_kind(f"PB{i}") in RULE_KINDS]
    if not rule:
        return ""
    lead = m.group(0)[:m.start("run") - m.start(0)]
    tail = m.group(0)[m.end("run") - m.start(0):]
    return lead + "kb/Work " + ", ".join(dict.fromkeys(rule)) + tail


def doc_pointers(line: str) -> str:
    """THE PROSE PASS for a .md line: pointers to notes that are not rule notes, and dates of decisions, are removed; a
    table or JSON cell that opened with a pointer does not keep the pointer's space."""
    before = line
    line = DOC_WHOLE.sub(_doc_run, line)
    line = DOC_TAIL.sub(_doc_run, line)
    line = DOC_HEAD.sub(_doc_run, line)
    line = DOC_OWNER_DATE.sub(lambda m: m.group(1) + " decision" if m.group(1) == "owner" else m.group(1), line)
    line = DOC_DATED_PARENTHESIS.sub("", line)
    return CELL_LEAD_SPACE.sub("", line) if line != before else line


def strip(paths: list[str]) -> int:
    """THE MECHANICAL PASS: remove every parenthetical pointer list from comment lines (`_pointer_list`); a .md file's
    prose also takes `doc_pointers`. A file whose result is not comment-only (`code_only` differs) is left as it was and named."""
    changed = refused = 0
    for p in files(paths):
        if p.suffix not in STRIP_SUFFIXES:
            continue
        text = p.read_text(encoding="utf-8")
        marks = {n for n, _ in comment_lines(p, text)}
        if not marks:
            continue
        lines = text.split("\n")
        new = [POINTER_LIST.sub(_pointer_list, l) if n in marks else l for n, l in enumerate(lines, 1)]
        if p.suffix == ".md":
            new = [doc_pointers(l) for l in new]
        for k in range(1, len(new)):   # a list that opened a line strands its sentence's punctuation: join it upward
            if new[k] != lines[k] and k in marks and (m := STRANDED.match(new[k])) and new[k - 1].strip():
                new[k - 1] = new[k - 1].rstrip() + m.group("p")
                lead, text_ = m.group("lead"), m.group("rest")
                if not text_:
                    new[k] = lead.rstrip()
                elif lead.strip():   # a comment marker: one space between it and the text
                    new[k] = f"{lead.rstrip()} {text_}"
                else:                # a docstring line: its indentation
                    new[k] = lead + text_
        if new == lines:
            continue
        out = "\n".join(new)
        try:
            ok = p.suffix == ".md" or code_only(p, text) == code_only(p, out)
        except SyntaxError:
            ok = False
        if not ok:
            print(f"LEFT {p.relative_to(REPO).as_posix()}: the pass would change code")
            refused += 1
            continue
        p.write_text(out, encoding="utf-8", newline="")
        changed += 1
    print(f"=== STRIP: {changed} file(s) changed, {refused} left as they were ===")
    return 0


HUNK = re.compile(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@", re.M)
SKIPPED_PARTS = ("bin", "obj", "node_modules", "__pycache__")


def _git(*args: str) -> bytes:
    done = subprocess.run(["git", *args], cwd=REPO, capture_output=True)
    if done.returncode != 0:
        raise SystemExit(f"comment_history: git {' '.join(args)} failed: {done.stderr.decode('utf-8', 'replace').strip()}")
    return done.stdout


def added_lines(base: str, rev: str, paths: list[str]) -> dict[str, set[int]]:
    """The line numbers, at REV, that REV adds or changes since its merge-base with BASE, per file (a deleted file has none)."""
    fork = _git("merge-base", base, rev).decode().strip()
    diff = _git("diff", "-U0", "--no-renames", "--diff-filter=AM", fork, rev, "--", *(paths or DEFAULT_ROOTS)).decode(
        "utf-8", "replace")
    out: dict[str, set[int]] = {}
    for block in re.split(r"^diff --git ", diff, flags=re.M)[1:]:
        head = re.search(r"^\+\+\+ b/(.+)$", block, re.M)
        if head is None:
            continue
        name = head.group(1).rstrip("\r")
        for m in HUNK.finditer(block):
            start, count = int(m.group(1)), int(m.group(2) if m.group(2) is not None else 1)
            out.setdefault(name, set()).update(range(start, start + count))
    return out


def added(base: str, rev: str, paths: list[str]) -> int:
    """THE LANDING RATCHET (kb/Work PB6973): a history mark on a comment line the change adds or changes is a violation; a
    mark on a line it leaves alone is not, so a file that already carries marks is no blocker. The text judged is REV's
    committed text, never the working copy. A comment the change moves or rewords is an added line, so it is judged
    afresh."""
    bad = checked = 0
    for name, lines in sorted(added_lines(base, rev, paths).items()):
        p = REPO / name
        if p.suffix not in SUFFIXES or any(part in SKIPPED_PARTS for part in p.parts) or record(p):
            continue
        text = _git("show", f"{rev}:{name}").decode("utf-8", "replace")
        if GENERATED_MARK.search("\n".join(text.split("\n")[:5])) or p.name.endswith((".g.cs", ".Designer.cs")) \
                or ".generated." in p.name:
            continue
        checked += 1
        for n, what, hit in violations(p, text):
            if n in lines:
                print(f"{name}:{n}: {what}: {hit}")
                bad += 1
    print(f"=== COMMENT HISTORY ADDED: {'GREEN' if not bad else 'RED'} — {bad} mark(s) on lines {rev} adds or changes in "
          f"{checked} file(s) since its merge-base with {base} (kb/Work PB6973) ===")
    return 1 if bad else 0


def main(argv: list[str]) -> int:
    if not argv or argv[0] not in ("scan", "count", "same", "strip", "added"):
        print(__doc__); return 2
    cmd, rest = argv[0], argv[1:]
    if cmd == "added":
        opts = {"--rev": "HEAD", "--base": "origin/main"}
        paths: list[str] = []
        while rest:
            if rest[0] in opts and len(rest) > 1:
                opts[rest[0]], rest = rest[1], rest[2:]
            elif rest[0].startswith("--"):
                print(__doc__); return 2
            else:
                paths, rest = [*paths, rest[0]], rest[1:]
        return added(opts["--base"], opts["--rev"], paths)
    if cmd == "same":
        return same(rest[0], rest[1:])
    if cmd == "strip":
        return strip(rest)
    per = {p: v for p in files(rest) if (v := violations(p))}
    if cmd == "count":
        for p, v in sorted(per.items(), key=lambda kv: -len(kv[1])):
            print(f"{len(v):6d}  {p.relative_to(REPO).as_posix()}")
    else:
        for p, v in per.items():
            for n, what, hit in v:
                print(f"{p.relative_to(REPO).as_posix()}:{n}: {what}: {hit}")
    total = sum(len(v) for v in per.values())
    print(f"=== COMMENT HISTORY: {'GREEN' if not total else 'RED'} — {total} mark(s) in {len(per)} file(s) (kb/Work PB6973) ===")
    return 1 if total else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
