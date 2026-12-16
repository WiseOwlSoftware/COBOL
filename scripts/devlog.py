#!/usr/bin/env python3
"""devlog.py — THE DEVLOG IS ONE FILE PER ENTRY under DEVLOG/, and this is its tool (kb/Work PB3025).

    python scripts/devlog.py new "<Title>" [--coord DIR]          write DEVLOG/NNNN-<slug>.md, numbered and stamped now;
                                                                   type the narrative below its header
    python scripts/devlog.py render [--since NNNN] [--out FILE]   the descending narrative (README, then newest first)
    python scripts/devlog.py next                                  the highest entry number in DEVLOG/
    python scripts/devlog.py --self-test

THE SHAPE. `DEVLOG/README.md` is the front matter. Every entry is its own file, `DEVLOG/NNNN-<slug>.md` (the number
zero-padded to four digits, the slug from the title), whose FIRST LINE is its header,
`## Entry NNNN — YYYY-MM-DD HH:MM TZ — Title`, followed by the body. The narrative a reader wants is RENDERED, never
committed: `render` prints the README and then every entry, newest (highest number) first, by concatenating the files
byte for byte; `DEVLOG.rendered.md` is the gitignored place to put it. One file per entry, so two branches never edit
the same file.

THE NUMBER. `new` takes it from `scripts/orchestrator/alloc.py devlog`, which reserves it in the coordination directory
outside every worktree, so two sessions on one host never take the same number. Two hosts can: two files then share
a number under different slugs, and render orders them by name. The history already holds such pairs (008-014 and
171-185 were used twice; 1191a-1191d carry a letter in the name), and early headers carry no time.
"""
from __future__ import annotations

import argparse
import datetime as dt
import pathlib
import re
import subprocess
import sys
import tempfile
import unicodedata
from standard_streams import ensure_utf8

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent
DIR = "DEVLOG"
README = "README.md"
DASH = "—"
ENTRY_NAME = re.compile(r"^(?P<num>\d{4,})(?P<sfx>[a-z]?)-(?P<slug>[a-z0-9]+(?:-[a-z0-9]+)*)\.md$")
SLUG_MAX = 60


def slugify(title: str) -> str:
    """Lowercase ASCII words joined by '-', at most SLUG_MAX characters, cut at a word boundary; 'entry' if empty."""
    ascii_ = unicodedata.normalize("NFKD", title).encode("ascii", "ignore").decode("ascii").lower()
    slug = re.sub(r"[^a-z0-9]+", "-", ascii_).strip("-")
    if len(slug) > SLUG_MAX:
        cut = slug[:SLUG_MAX + 1]
        slug = cut[:cut.rfind("-")] if "-" in cut else slug[:SLUG_MAX]
    return slug or "entry"


def entry_name(num: int, sfx: str, title: str) -> str:
    return f"{num:04d}{sfx}-{slugify(title)}.md"


def key_of(name: str) -> tuple[int, str, str] | None:
    """(number, letter, slug) of an entry file name; None when the name is not an entry's."""
    m = ENTRY_NAME.match(name)
    return (int(m.group("num")), m.group("sfx"), m.group("slug")) if m else None


def zone_abbrev(now: dt.datetime) -> str:
    """The zone as `date +%Z` prints it (PDT); Windows' tzname is spelled out ('Pacific Daylight Time')."""
    name = now.tzname() or "UTC"
    return "".join(w[0] for w in name.split()) if " " in name else name


def header(number: int, now: dt.datetime, title: str) -> str:
    return f"## Entry {number} {DASH} {now.strftime('%Y-%m-%d %H:%M')} {zone_abbrev(now)} {DASH} {title}"


def worktree_files(repo: pathlib.Path) -> dict[str, str]:
    """{file name: text, LF} of DEVLOG/ in the working tree (a CRLF checkout reads the same as the committed LF)."""
    d = repo / DIR
    if not d.is_dir():
        return {}
    return {p.name: p.read_bytes().decode("utf-8").replace("\r\n", "\n") for p in d.iterdir() if p.is_file()}


def entries(names) -> list[tuple[tuple[int, str, str], str]]:
    """[(key, name)] of the entry files, newest first: by number, then letter, then slug (1191d above 1191a)."""
    return sorted(((k, n) for n in names if (k := key_of(n))), reverse=True)


def highest(names) -> int:
    """The highest entry number among file names (a {name: text} dict iterates its names)."""
    return max((k[0] for n in names if (k := key_of(n))), default=0)


def names_in(repo: pathlib.Path) -> list[str]:
    """The file names of DEVLOG/ in the working tree, without reading any file."""
    d = repo / DIR
    return [p.name for p in d.iterdir() if p.is_file()] if d.is_dir() else []


def render(files: dict[str, str], since: int | None = None) -> str:
    """The README, then every entry newest first, each file's text exactly as written (a file that does not end in a
    newline gets one). With `since`, only the entries numbered `since` and above, without the README."""
    parts = [] if since is not None or README not in files else [files[README]]
    for (num, _, _), name in entries(files):
        if since is None or num >= since:
            parts.append(files[name])
    return "".join(p if p.endswith("\n") else p + "\n" for p in parts)


def write_new(repo: pathlib.Path, number: int, title: str, now: dt.datetime) -> pathlib.Path:
    """Write the entry file with its header and an empty body; refuses a name that exists."""
    path = repo / DIR / entry_name(number, "", title)
    if path.exists():
        raise SystemExit(f"⛔ {path} exists")
    path.write_bytes((header(number, now, title) + "\n\n").encode("utf-8"))
    return path


def allocate(repo: pathlib.Path, coord: str | None) -> int:
    cmd = [sys.executable, str(HERE / "orchestrator" / "alloc.py"), "devlog", "--repo", str(repo)]
    if coord:
        cmd += ["--coord", coord]
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
    if r.returncode != 0:
        raise SystemExit(f"⛔ alloc.py devlog exited {r.returncode}: {r.stderr.strip()}")
    return int(r.stdout.strip().splitlines()[-1])


def self_test() -> int:
    results = []

    def check(label, got, want):
        results.append((label, got == want, got))

    check("slug", slugify("PB7245: the compiler was right — ten wrong expectations"),
          "pb7245-the-compiler-was-right-ten-wrong-expectations")
    check("slug empty", slugify("—"), "entry")
    check("slug cut at a word", len(slugify("word " * 30)) <= SLUG_MAX and not slugify("word " * 30).endswith("-"),
          True)
    names = ["README.md", "0185a-x.md", "0185b-x.md", "1191-a.md", "1191d-b.md", "4801-b.md", "4801-a.md", "notes.txt"]
    check("order", [n for _, n in entries(names)],
          ["4801-b.md", "4801-a.md", "1191d-b.md", "1191-a.md", "0185b-x.md", "0185a-x.md"])
    check("highest", highest(names), 4801)
    files = {"README.md": "front\n", "0002-b.md": "## Entry 2\n", "0001-a.md": "## Entry 1"}
    check("render", render(files), "front\n## Entry 2\n## Entry 1\n")
    check("render since", render(files, 2), "## Entry 2\n")
    now = dt.datetime(2026, 12, 16, 9, 5, tzinfo=dt.timezone.utc)
    check("header", header(4801, now, "T"), f"## Entry 4801 {DASH} 2026-12-16 09:05 UTC {DASH} T")
    with tempfile.TemporaryDirectory() as d:
        repo = pathlib.Path(d)
        (repo / DIR).mkdir()
        p = write_new(repo, 7, "A title", now)
        check("new name", p.name, "0007-a-title.md")
        check("new text", p.read_text(encoding="utf-8"), header(7, now, "A title") + "\n\n")
        try:
            write_new(repo, 7, "A title", now)
            check("new refuses an existing name", "wrote", "refused")
        except SystemExit:
            check("new refuses an existing name", "refused", "refused")
    bad = [r for r in results if not r[1]]
    for label, good, got in results:
        print(f"  {'ok ' if good else 'BAD'} {label}" + ("" if good else f": {got!r}"))
    print(f"=== DEVLOG SELF-TEST: {'PASS' if not bad else 'FAIL'} ({len(results) - len(bad)}/{len(results)}) ===")
    return 1 if bad else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split(chr(10))[0])
    ap.add_argument("--self-test", action="store_true")
    sub = ap.add_subparsers(dest="cmd")
    n = sub.add_parser("new", help="write a new numbered, stamped entry file")
    n.add_argument("title")
    n.add_argument("--coord", help="the coordination directory alloc.py reserves the number in")
    r = sub.add_parser("render", help="print the descending narrative")
    r.add_argument("--since", type=int, help="only the entries numbered this and above, without the README")
    r.add_argument("--out", help="write it here (DEVLOG.rendered.md is gitignored) instead of stdout")
    sub.add_parser("next", help="the highest entry number in DEVLOG/")
    for p in sub.choices.values():
        p.add_argument("--repo", default=None, help="a checkout of the repository (default: the current one)")
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    if not a.cmd:
        ap.error("a command is required")
    if a.repo:
        repo = pathlib.Path(a.repo)
    else:
        top = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True)
        if top.returncode != 0:
            print("=== DEVLOG: NOT RUN (not inside a git work tree) ===")
            return 2
        repo = pathlib.Path(top.stdout.strip())
    if a.cmd == "next":
        print(highest(names_in(repo)))
        return 0
    if a.cmd == "new":
        path = write_new(repo, allocate(repo, a.coord), a.title, dt.datetime.now().astimezone())
        print(path)
        return 0
    files = worktree_files(repo)
    text = render(files, a.since)
    if a.out:
        pathlib.Path(a.out).write_bytes(text.encode("utf-8"))
        print(f"wrote {a.out} ({text.count(chr(10)):,} lines, {len(entries(files)):,} entries)")
    else:
        sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
