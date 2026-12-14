#!/usr/bin/env python3
"""Every coverage point of the catalog can be earned: a witness text for each, credited by the matcher (DESIGN-conformance-suite.md
section 3.4).

A point no legal program can earn is a catalog error (a figure read into a tree that does not derive what the page prints, a
point named for an event the matcher cannot see), and left in the catalog it keeps the `points` term of the suite's status
above zero for ever, however many tests the content slices write. This module finds each such point at `coverage.py --check`,
before a slice meets it: for every point of every format it builds, from the format's tree alone, a token text on which that
point's event happens (`witness`), runs the matcher over it, and reports the point when the matcher does not credit it.

A witness is the shortest text that carries the event and leaves everything else out: the event's node is written or left out,
repeated twice, or written alone or out of order, and every other portion of the format is left out when the format lets it be and
is written in its shortest form when it does not. The text is built from the tree, never from the matcher, so a matcher that
fails to credit an event a format's text carries shows here.
"""
from __future__ import annotations

import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import coverage  # noqa: E402
import formats  # noqa: E402
import points  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402  (coverage put scripts/ on the path)

Token = coverage.Token

#: The operand tokens a witness tries, in order, for an operand no other reading names: the first one `coverage.operand_ok` takes.
CANDIDATES: tuple[Token, ...] = (("", "id"), ("", "int"), ("", "str"), ("", "num"), ("dataReference", "ph"), ("literal", "ph"),
                                 ("arithmeticExpression", "ph"), ("condition", "ph"))


def operand_token(stem: str) -> Token:
    """One token the matcher takes as the operand `stem`."""
    if stem in coverage.DIVISIONS:
        return (coverage.DIVISIONS[stem], "ph")
    if stem in coverage.STATEMENT_RUN:
        return (coverage.STATEMENT, "ph")
    for tok in CANDIDATES:
        if coverage.operand_ok(stem, tok):
            return tok
    raise points.CatalogError(f"no token the matcher takes as the operand {stem!r}")


class Witness:
    """The shortest texts of one format's tree: `minimal` (possibly empty), `nonempty` (at least one token) and, for a point,
    the text carrying its event (`carrying`)."""

    def __init__(self, root: formats.Node) -> None:
        self.root = root
        self.nodes = points.number(root)
        self._minimal: dict[int, list[Token]] = {}
        self._nonempty: dict[int, list[Token] | None] = {}

    def minimal(self, n: formats.Node) -> list[Token]:
        key = id(n)
        if key not in self._minimal:
            self._minimal[key] = self._shortest(n)
        return self._minimal[key]

    def _shortest(self, n: formats.Node) -> list[Token]:
        k = n.kind
        if k in (formats.OPTIONAL, formats.OPT):
            return []
        if k == formats.WORD:
            return [("", "int")] if n.text.isdigit() else [(n.text, "kw")]
        if k == formats.OPERAND:
            return [operand_token(n.text)]
        if k == formats.SEQ:
            return [t for kid in n.kids for t in self.minimal(kid)]
        if k in (formats.ALT, formats.BAR):
            return min((self.minimal(kid) for kid in n.kids), key=len)
        if k == formats.REP:
            return self.minimal(n.kids[0])
        raise AssertionError(k)

    def nonempty(self, n: formats.Node) -> list[Token] | None:
        """The shortest text of `n` with at least one token, or None when `n` derives none."""
        key = id(n)
        if key not in self._nonempty:
            self._nonempty[key] = self._shortest_nonempty(n)
        return self._nonempty[key]

    def _shortest_nonempty(self, n: formats.Node) -> list[Token] | None:
        k = n.kind
        if k == formats.WORD:
            return self.minimal(n)
        if k == formats.OPTIONAL:
            return [(n.text, "kw")]
        if k == formats.OPERAND:
            return self.minimal(n)
        if k in (formats.OPT, formats.REP):
            return self.nonempty(n.kids[0])
        if k in (formats.ALT, formats.BAR):
            options = [w for kid in n.kids if (w := self.nonempty(kid)) is not None]
            return min(options, key=len) if options else None
        if k == formats.SEQ:
            options = []
            for i, kid in enumerate(n.kids):
                if (w := self.nonempty(kid)) is not None:
                    options.append([t for j, other in enumerate(n.kids) for t in (w if j == i else self.minimal(other))])
            return min(options, key=len) if options else None
        raise AssertionError(k)

    # -- the text carrying one event of one node
    def carrying(self, target: formats.Node, event: str) -> list[Token] | None:
        """The shortest text of the whole format on which `event` happens at `target`, or None when the tree has none."""
        return self._through(self.root, target, event)

    def _at(self, n: formats.Node, event: str) -> list[Token] | None:
        """The text of `n` itself on which `event` happens at `n`."""
        if event == "format":
            return self.minimal(n)
        if event == "omit":
            return [] if points.nullable(n) else None
        if event == "written":
            return self.nonempty(n)
        if event == "rep":
            once = self.nonempty(n.kids[0])
            return None if once is None else once + once
        if event == "order":
            if len(n.kids) < 2:
                return None
            first, second = self.nonempty(n.kids[1]), self.nonempty(n.kids[0])
            return None if first is None or second is None else first + second
        if event == "alone":
            return self.nonempty(n)
        raise AssertionError(event)

    def _through(self, n: formats.Node, target: formats.Node, event: str) -> list[Token] | None:
        if n is target:
            return self._at(n, event)
        for i, kid in enumerate(n.kids):
            if not self._contains(kid, target):
                continue
            inner = self._through(kid, target, event)
            if inner is None or n.kind != formats.SEQ:
                return inner
            return [t for j, other in enumerate(n.kids) for t in (inner if j == i else self.minimal(other))]
        return None

    @staticmethod
    def _contains(n: formats.Node, target: formats.Node) -> bool:
        return n is target or any(Witness._contains(k, target) for k in n.kids)


def unreachable(catalog: dict) -> list[str]:
    """The points of `catalog` the matcher credits on no witness text, as `<point id>: <why>`; empty when every point can be earned."""
    out: list[str] = []
    for row, fmts in catalog["rows"].items():
        for f in fmts:
            root = formats.from_json(f["tree"])
            w = Witness(root)
            for p in f["points"]:
                target = w.nodes[p["node"]]
                text = w.carrying(target, p["event"])
                if text is None:
                    out.append(f"{p['id']}: the format's tree has no text on which the event happens")
                    continue
                m = coverage.Matcher(root, text)
                if not m.credit():
                    out.append(f"{p['id']}: the witness text {' '.join(t[0] or t[1] for t in text)!r} is no text of the format")
                elif (id(target), p["event"]) not in m.events:
                    out.append(f"{p['id']}: the matcher does not credit the event on its witness text "
                               f"{' '.join(t[0] or t[1] for t in text)!r}")
    return out


def main(argv: list[str]) -> int:
    data = points.load()
    bad = unreachable(data)
    for line in bad:
        print(line)
    n = sum(len(f["points"]) for fm in data["rows"].values() for f in fm)
    print(f"=== REACHABLE 85: {'every point of ' + str(n) + ' can be earned' if not bad else str(len(bad)) + ' point(s) of ' + str(n) + ' cannot be earned'} ===")
    return 1 if bad else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
