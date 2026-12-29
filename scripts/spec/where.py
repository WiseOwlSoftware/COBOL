#!/usr/bin/env python3
"""where.py — where is a spec clause implemented?  Orientation in one call instead of a grep survey.

Every rule the compiler implements carries its § citation in a comment (project rule: spec-to-code traceability),
so the citations ARE the index. Given a clause (and optionally a rule), print the source files that cite it,
ranked by citation count, with the first few cited lines each — plus the kb/Work notes and goldens that name it.

    python scripts/spec/where.py 13.18.63            # every file citing §2023:13.18.63 or a sub-clause
    python scripts/spec/where.py 13.18.63.3 SR2      # only lines that also name the rule
    python scripts/spec/where.py 14.9.39 --top 5 --lines 2

Measured motivation (waves 45–57, 81 implementer/finisher transcripts): searching and reading the codebase was
46 % of their tokens, the single largest cost; each agent re-surveyed the same subsystems from scratch.
"""
import argparse, collections, pathlib, re, sys
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import citation  # noqa: E402  (the one citation format and its parser)

ROOT = pathlib.Path(__file__).resolve().parents[2]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('clause', help='a 2023 clause (13.18.63) or its citation (§2023:13.18.63.3)')
    ap.add_argument('rule', nargs='?', help='optional rule token, e.g. SR2, GR4, r6')
    ap.add_argument('--top', type=int, default=12)
    ap.add_argument('--lines', type=int, default=3)
    a = ap.parse_args()
    try:
        cited = citation.parse(a.clause) if a.clause.startswith('§') else citation.Citation(2023, a.clause)
    except citation.CitationError as e:  # the parser's reason, as cite.py and citation.py print it
        print(f'FAIL: {e}')
        return 1
    if cited.edition != 2023:
        sys.exit(f"where.py indexes the citations of the 2023 standard; {a.clause} cites {cited.edition}")
    cpat = re.compile(citation.clause_pattern(cited.locator))
    rpat = re.compile(r'\b' + re.escape(a.rule) + r'\b', re.I) if a.rule else None
    hits = collections.defaultdict(list)
    for base, globs in (('src', ('*.cs', '*.g4')), ('tests', ('*.cs',)), ('kb/Work', ('*.md',)),
                        ('conformance-suite/gnucobol/records', ('*.md',)), ('docs', ('*.md',))):
        for g in globs:
            for p in (ROOT / base).rglob(g):
                if 'Generated' in p.parts or 'bin' in p.parts or 'obj' in p.parts:
                    continue
                try:
                    text = p.read_text(encoding='utf-8', errors='ignore')
                except OSError:
                    continue
                if not cpat.search(text):
                    continue
                for i, line in enumerate(text.split('\n'), 1):  # LF only: splitlines also breaks at U+2028 in a literal
                    if cpat.search(line) and (rpat is None or rpat.search(line)):
                        hits[p.relative_to(ROOT).as_posix()].append((i, line.strip()))
    if not hits:
        print(f'no citation of §2023:{a.clause}' + (f' {a.rule}' if a.rule else '') + ' — the rule may be unimplemented; '
              'check the traceability inventory row and kb/Work before surveying')
        return 1
    groups = collections.OrderedDict((k, []) for k in ('src', 'tests', 'kb/Work', 'conformance-suite/gnucobol', 'docs'))
    for f, ls in hits.items():
        key = next((k for k in groups if f.startswith(k + '/')), f.split('/')[0])
        groups.setdefault(key, []).append((f, ls))
    for key, items in groups.items():
        if not items:
            continue
        items.sort(key=lambda x: -len(x[1]))
        print(f'== {key}: {len(items)} file(s)')
        for f, ls in items[:a.top]:
            print(f'  {f}  ({len(ls)})')
            for i, line in ls[:a.lines]:
                print(f'      :{i}  {line[:150]}')
        if len(items) > a.top:
            print(f'  … {len(items) - a.top} more (--top)')
    return 0


if __name__ == '__main__':
    ensure_utf8()
    sys.exit(main())
