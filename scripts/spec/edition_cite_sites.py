#!/usr/bin/env python3
"""THE CITE-FAMILY CALLS OF THE COMPILER, AND WHETHER THEIR EDITION SLOTS AGREE: what
`audit_code_citations.py` AGREEMENT runs (docs/rearchitecture/DESIGN-edition-rules.md §8, step 1).

A diagnostic site writes the citation of each edition in place (`EditionInfo.Cite(y1985, later, y2002, y2014)` and its
siblings, or an `EditionCite` row). Every one of them may name a real clause and still name the wrong rule, so two things are compared:

  CHAIN     — the 2002 or 2014 citation a site writes is the one the same-words chain derives for its 2023 citation
              (`iso_rule_chains.derive`, the map `EditionInfo.CitingInForce` rewrites messages with);
  SITES     — the sites of one 2023 rule name one counterpart in each edition.

The value compared is the one the edition PRINTS: a slot left null prints the next one (`EditionInfo.Choose`), and a
printed 2023 citation is restated by the chain. Citations are compared by meaning (edition, clause, rule): `ISO `, a
comma, and a `Format n` or paragraph (`p<n>`) suffix (which narrows within a clause, where the chain has no counterpart)
are spellings. A difference the texts justify is listed with its reason in
`data/cite-agreement.json`, one entry per 2023 rule and edition; an entry no site uses is refused.

A call one of whose slots is computed (an interpolated rule number, a variable, a conditional) is not compared; the
audit prints how many there are.
"""
from __future__ import annotations

import collections
import dataclasses
import json
import pathlib
import re
import sys
from collections.abc import Mapping

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
sys.path.insert(1, str(pathlib.Path(__file__).resolve().parents[1]))
import citation  # noqa: E402  (the one citation parser)
import csharp_modifiers  # noqa: E402  (scripts/: the C# modifier vocabulary by position)
import gen_diagnostics  # noqa: E402  (scripts/: the rows of the diagnostics, whose arms cite by edition)

#: The generated 2023-to-2002/2014 maps (`iso_rule_chains.py --check` holds them equal to the transcriptions' derivation).
CHAINS = "src/WiseOwl.Cobol.Editions/RuleChains.Iso.g.cs"

#: Each Cite-family method: its parameters in order, then where the four slots (1985, 2023, 2002, 2014) come from.
#: `CiteByChain` reads its 1985 citation from the lineage, which `rule_chains.py` checks.
FAMILY: dict[str, tuple[tuple[str, ...], tuple[str | None, str, str, str]]] = {
    "Cite": (("y1985", "later", "y2002", "y2014"), ("y1985", "later", "y2002", "y2014")),
    "CiteFrom2002": (("y2002", "later", "y2014"), ("y2002", "later", "y2002", "y2014")),
    "CiteFrom2014": (("y2014", "later"), ("y2014", "later", "y2014", "y2014")),
    "CiteByChain": (("rule2023", "y2002", "y2014"), (None, "rule2023", "y2002", "y2014")),
    "CiteRemoved2014": (("y1985", "y2002", "removedIn2014"), ("y1985", "removedIn2014", "y2002", "removedIn2014")),
}
FAMILY.update({
    "CiteRule": FAMILY["Cite"],
    "CiteRuleFrom2002": FAMILY["CiteFrom2002"],
    "CiteRuleFrom2014": FAMILY["CiteFrom2014"],
    "CiteRuleByChain": FAMILY["CiteByChain"],
    "CiteRuleRemoved2014": FAMILY["CiteRemoved2014"],
})
CALL = re.compile(r"(?<![\w])(" + "|".join(sorted(FAMILY, key=len, reverse=True)) + r")\s*\(")
#: An `EditionCite` (the same four slots as a table's row), written `new EditionCite(…)` or target-typed with an
#: `Iso2002:` or `Iso2014:` argument.
TABLE = re.compile(r"\bnew(\s+EditionCite)?\s*\(")
TABLE_PARAMS = ("Iso2023", "Sequential1985", "Relative1985", "Indexed1985", "Iso2002", "Iso2014")
#: A method's own declaration, not a call of it. `new` also opens an expression, so it does not tell a declaration.
DECLARATION = re.compile(r"\b" + csharp_modifiers.alternation(csharp_modifiers.MEMBER - {"new"}) + r"\b[^;={}()]*$")
EXCEPTIONS = pathlib.Path(__file__).resolve().parent / "data" / "cite-agreement.json"


class _Computed:
    def __repr__(self) -> str:
        return "<computed>"


#: A slot whose value is not one string literal.
COMPUTED = _Computed()
#: A hole of a diagnostic arm's text for a value of its site.
VALUE = re.compile(r"\{\d+\}")


# ── READING C# ────────────────────────────────────────────────────────────────────────────────────────────────────

_OPEN_STRING = re.compile(r'(\$+@?|@\$*)?("{3,}|")')


def _string_end(s: str, i: int, mask: bytearray | None) -> int | None:
    """The index after the string literal opening at `i` (None where none opens), marking its literal text in `mask`.
    An interpolation hole is code, and is read as code."""
    m = _OPEN_STRING.match(s, i)
    if m is None:
        return None
    prefix, quote = m[1] or "", m[2]
    verbatim, dollars, raw = "@" in prefix, prefix.count("$"), len(quote) >= 3
    j, n = m.end(), len(s)

    def mark(a: int, b: int) -> None:
        if mask is not None:
            mask[a:b] = b"\x01" * (b - a)

    start = i
    while j < n:
        if raw and s.startswith(quote, j):
            mark(start, j + len(quote))
            return j + len(quote)
        if not raw and s[j] == '"':
            if verbatim and s.startswith('""', j):
                j += 2
                continue
            mark(start, j + 1)
            return j + 1
        if not raw and not verbatim and s[j] == "\\":
            j += 2
            continue
        if dollars and s[j] == "{":
            run = 0
            while j + run < n and s[j + run] == "{":
                run += 1
            if (not raw and run % 2 == 0) or (raw and run < dollars):
                j += run
                continue
            mark(start, j + run)
            j = _code_end(s, j + run, mask, hole=True)
            start = j
            continue
        j += 1
    mark(start, n)
    return n


def _code_end(s: str, i: int, mask: bytearray | None, hole: bool = False) -> int:
    """Read code from `i`, marking comments and literal text in `mask`: to the end, or, in an interpolation hole, to
    the `}` that closes it (its index, which the string scan reads on from)."""
    depth, n = 0, len(s)
    while i < n:
        c = s[i]
        if c == "/" and s.startswith("//", i):
            end = s.find("\n", i)
            end = n if end < 0 else end
            if mask is not None:
                mask[i:end] = b"\x01" * (end - i)
            i = end
            continue
        if c == "/" and s.startswith("/*", i):
            end = s.find("*/", i + 2)
            end = n if end < 0 else end + 2
            if mask is not None:
                mask[i:end] = b"\x01" * (end - i)
            i = end
            continue
        if c in '"$@' and (end := _string_end(s, i, mask)) is not None:
            i = end
            continue
        if c == "'" and (m := re.compile(r"'(?:\\.[^']*|[^\\'])'").match(s, i)):
            if mask is not None:
                mask[i:m.end()] = b"\x01" * (m.end() - i)
            i = m.end()
            continue
        if c == "{":
            depth += 1
        elif c == "}":
            if hole and depth == 0:
                return i
            depth -= 1
        i += 1
    return n


def _arguments(s: str, i: int) -> list[str]:
    """The argument texts of the call whose `(` is at `i - 1`, comments removed."""
    args, part, depth, n = [], [], 0, len(s)
    while i < n:
        c = s[i]
        if c == "/" and s.startswith("//", i):
            i = s.find("\n", i)
            i = n if i < 0 else i
            continue
        if c == "/" and s.startswith("/*", i):
            end = s.find("*/", i + 2)
            i = n if end < 0 else end + 2
            continue
        if c in '"$@' and (end := _string_end(s, i, None)) is not None:
            part.append(s[i:end])
            i = end
            continue
        if c in "([{":
            depth += 1
        elif c in ")]}":
            if depth == 0:
                break
            depth -= 1
        elif c == "," and depth == 0:
            args.append("".join(part).strip())
            part = []
            i += 1
            continue
        part.append(c)
        i += 1
    args.append("".join(part).strip())
    return args


_LITERAL = re.compile(r'\$?"((?:[^"\\\n{}]|\\.)*)"')


def _value(text: str) -> str | None | _Computed:
    """A string literal (or a concatenation of them) as its text, `null` as None, anything else COMPUTED."""
    if text in ("null", "null!", "default"):
        return None
    out, i = [], 0
    while True:
        if (m := _LITERAL.match(text, i)) is None:
            return COMPUTED
        out.append(m[1].replace('\\"', '"'))
        i = m.end()
        if i == len(text):
            return "".join(out)
        if (plus := re.compile(r"\s*\+\s*").match(text, i)) is None:
            return COMPUTED
        i = plus.end()


@dataclasses.dataclass(frozen=True)
class Call:
    """One Cite-family call: where it is and its four slots."""
    file: str
    line: int
    method: str
    y1985: object
    y2023: object
    y2002: object
    y2014: object

    @property
    def site(self) -> str:
        return f"{self.file}:{self.line}"

    @property
    def compared(self) -> bool:
        return COMPUTED not in (self.y2023, self.y2002, self.y2014)


def calls_in(rel: str, text: str) -> list[Call]:
    """Every Cite-family call and `EditionCite` of one C# source."""
    if not CALL.search(text) and not TABLE.search(text):
        return []
    mask = bytearray(len(text))
    _code_end(text, 0, mask)
    out = []
    for m in TABLE.finditer(text):
        if mask[m.start()]:
            continue
        values: dict[str, object] = dict.fromkeys(TABLE_PARAMS)
        arguments = _arguments(text, m.end())
        if not any(re.match(r"Iso20(02|14)\s*:", a) for a in arguments) and m[1] is None:
            continue        # a target-typed `new` of another type
        for position, argument in enumerate(arguments):
            named = re.match(r"(\w+)\s*:(?!:)\s*", argument)
            name = named[1] if named else TABLE_PARAMS[position] if position < len(TABLE_PARAMS) else None
            if name in values:
                values[name] = _value(argument[named.end():] if named else argument)
        out.append(Call(rel, text.count("\n", 0, m.start()) + 1, "EditionCite",
                        values["Sequential1985"], values["Iso2023"], values["Iso2002"], values["Iso2014"]))
    for m in CALL.finditer(text):
        if mask[m.start()] or DECLARATION.search(text, text.rfind("\n", 0, m.start()) + 1, m.start()):
            continue
        params, slots = FAMILY[m[1]]
        values: dict[str, object] = {}
        for position, argument in enumerate(_arguments(text, m.end())):
            named = re.match(r"(\w+)\s*:(?!:)\s*", argument)
            name = named[1] if named else params[position] if position < len(params) else None
            if name is not None:
                values[name] = _value(argument[named.end():] if named else argument)
        if not set(values) <= set(params) or len(values) != len(params):
            continue        # another method of the same name (a different parameter list)
        out.append(Call(rel, text.count("\n", 0, m.start()) + 1, m[1],
                        *(None if p is None else values[p] for p in slots)))
    return out


def read_calls(root: pathlib.Path) -> list[Call]:
    out: list[Call] = []
    for path in sorted((root / "src").rglob("*.cs")):
        if {"obj", "bin"} & set(path.relative_to(root).parts) or path.name.endswith(".g.cs"):
            continue
        out += calls_in(path.relative_to(root).as_posix(), path.read_text(encoding="utf-8-sig", errors="replace"))
    return out + [arm_call(where, slots) for where, slots in gen_diagnostics.arm_citations(gen_diagnostics.read(root))]


def arm_call(where: str, slots: Mapping[str, str | None]) -> Call:
    """The citation of a diagnostic arm as the call that cites the same: one whose COBOL-2002 slot holds a COBOL-2014 rule names no rule
    of COBOL-2002, as `CiteFrom2014` says. A slot with a hole for a value of the site is computed."""
    method = "CiteFrom2014" if (slots["y2002"] or "").startswith("§2014:") else "Cite"
    return Call(where, 1, method, *(COMPUTED if VALUE.search(slots[s] or "") else slots[s] for s in ("y1985", "later", "y2002", "y2014")))


# ── COMPARING ─────────────────────────────────────────────────────────────────────────────────────────────────────


def meaning(slot: str) -> tuple[str, ...]:
    """The citations a slot names, each by edition, clause and rule, in order: `ISO `, punctuation, and a `Format n`
    or paragraph suffix are spellings, not meaning."""
    text = re.sub(r",\s*(?=(?:item|Format) \d)", " ", slot)
    out = []
    for c in citation.scan(text):
        rule = None if c.error or re.match(r"Format |p\d+$", c.rule or "") else c.rule
        out.append(f"§{c.edition}:{c.locator}" + (f" {rule}" if rule else ""))
    return tuple(out)


def derived(chain: tuple[dict[str, str], dict[str, str]], cites: tuple[str, ...]) -> tuple[str, ...] | None:
    """The chain's counterpart of EVERY citation of `cites` (the rule `RuleChains.InForce` rewrites a message by), or
    None."""
    rules, clauses = chain
    out = [rules.get(c) or clauses.get(c) for c in cites]
    return tuple(out) if out and all(out) else None


def printed(call: Call, edition: int) -> str | None:
    """The slot `EditionInfo.Choose` prints at `edition`, where it is not the 2023 one."""
    return call.y2002 if edition == 2002 else call.y2014 or call.y2002


def generated_chains(root: pathlib.Path) -> dict[int, tuple[dict[str, str], dict[str, str]]]:
    """For 2002 and 2014, (2023 rule -> the edition's, 2023 clause -> the edition's), as `RuleChains.Iso.g.cs` holds."""
    text = (root / CHAINS).read_text(encoding="utf-8-sig")

    def table(name: str) -> dict[str, str]:
        body = re.search(name + r" = new.*?\{(.*?)\}\.ToFrozenDictionary", text, re.S)
        entries = dict(re.findall(r'\["([^"]+)"\] = "([^"]+)"', body[1])) if body else {}
        if not entries:
            raise ValueError(f"{CHAINS}: no entries of {name}")
        return entries

    return {e: (table(f"Rules{e}"), table(f"Clauses{e}")) for e in (2002, 2014)}


def read_exceptions(path: pathlib.Path = EXCEPTIONS) -> list[dict]:
    """Each listed difference: `rule` (the 2023 citation or citations), `edition`, `citations` (what sites may print
    there besides the chain's counterpart) and `reason`."""
    entries = json.loads(path.read_text(encoding="utf-8"))["differences"]
    for e in entries:
        if set(e) != {"rule", "edition", "citations", "reason"} or not e["reason"].strip() or e["edition"] not in (2002, 2014):
            raise ValueError(f"{path.name}: an entry is rule, edition (2002 or 2014), citations and a reason: {e}")
    return entries


def findings(calls: list[Call], chains: dict[int, tuple[dict[str, str], dict[str, str]]],
             exceptions: list[dict]) -> list[tuple[str, str, str, str]]:
    """AGREEMENT over `calls`: (kind, site, 2023 citation, message)."""
    out: list[tuple[str, str, str, str]] = []
    allowed = {(meaning(e["rule"]), e["edition"]): {meaning(c) for c in e["citations"]} for e in exceptions}
    used: dict[tuple, set] = collections.defaultdict(set)
    groups: dict[tuple[str, ...], list[Call]] = collections.defaultdict(list)
    for c in calls:
        if not c.compared or c.y2023 is None:
            continue
        key = meaning(c.y2023)
        if not key or not all(k.startswith("§2023:") for k in key):
            continue        # the rule of a construct COBOL-2014 removed: its "later" slot is 2014's record of it
        groups[key].append(c)
    for key, sites in sorted(groups.items()):
        name = ", ".join(key)
        for edition in (2002, 2014):
            here: dict[tuple[str, ...], list[Call]] = collections.defaultdict(list)
            want = derived(chains[edition], key)
            for c in sites:
                slot = printed(c, edition)
                value = meaning(slot) if slot is not None else ()
                if edition == 2002 and c.method in ("CiteFrom2014", "CiteRuleFrom2014"):
                    value = ()      # the site says COBOL-2002 has no such rule; the slot holds the introducing edition's
                elif value in ((), key):
                    value = want or ()      # the 2023 citation prints, restated by the chain where it derives one
                elif value not in allowed.get((key, edition), ()) and any(
                        not v.startswith(f"§{edition}:") for v in value):
                    out.append(("AGREEMENT-EDITION", c.site, name,
                                f"prints {slot!r} at COBOL-{edition}: write COBOL-{edition}'s own citation"))
                    continue
                here[value].append(c)
            listed = allowed.get((key, edition), set())
            used[(key, edition)] |= set(here) & listed
            others = set(here) - listed - ({want} if want else set())
            if not others or (want is None and len(here) == 1):
                continue
            expected = (f"the same words stand at {', '.join(want)}" if want
                        else "the sites disagree: " + " | ".join(sorted(", ".join(v) or "none" for v in here)))
            for value in sorted(others):
                for c in here[value]:
                    out.append(("AGREEMENT-CHAIN" if want else "AGREEMENT-SITES", c.site, name,
                                f"cites {', '.join(value) or 'no rule'} at COBOL-{edition}, and {expected}; correct "
                                f"the site, or list the difference and its reason in scripts/spec/data/{EXCEPTIONS.name}"))
    for (key, edition), values in allowed.items():
        for value in sorted(values - used[(key, edition)]):
            out.append(("AGREEMENT-STALE", f"scripts/spec/data/{EXCEPTIONS.name}", ", ".join(key),
                        f"no site prints {', '.join(value) or 'none'} at COBOL-{edition}: delete it from the entry"))
    return out


# ── SELF-TEST ─────────────────────────────────────────────────────────────────────────────────────────────────────

_PROBE = '''
    internal string Cite(string y1985, string later, string? y2002, string? y2014) => Choose(y1985, later, y2002, y2014);
    // a comment: Cite("x", "y", null, null)
    void M() => Error($"{where}: {Edition.CiteRule("§1985:VI.1", "§2023:14.9.1.3 SR1", y2014: "§2014:14.9.1.2 SR1",
        y2002: "§2002:14.8.1.2 SR1")} and {"Cite(" + x}");
    void N() => Edition.CiteFrom2002("§2002:" + "7.1", $"§2023:14.9.1.3 SR{n}", null);
    static readonly EditionCite Row = new("ISO §2023:14.9.1.3 SR1", Iso2014: "§2014:14.9.1.2 SR1");
    object o = new("not a citation row");
'''


def self_test() -> bool:
    ok = True

    def check(good: bool, what: str) -> None:
        nonlocal ok
        print(f"  {'ok  ' if good else 'FAIL'} AGREEMENT {what}")
        ok &= good

    got = calls_in("p.cs", _PROBE)
    check([(c.method, c.y2002, c.y2014, c.compared) for c in got]
          == [("EditionCite", None, "§2014:14.9.1.2 SR1", True), ("CiteRule", "§2002:14.8.1.2 SR1", "§2014:14.9.1.2 SR1", True), ("CiteFrom2002", "§2002:7.1", None, False)],
          "reads calls in interpolation holes and named arguments and EditionCite rows, not declarations, comments or literal text")
    check(meaning("ISO §2002:8.3.1.2.2.2, item 3") == meaning("§2002:8.3.1.2.2.2 item 3")
          and meaning("§2002:14.8.11.1 Format 1") == meaning("§2002:14.8.11.1")
          and meaning("§2002:6.3.1 p4") == meaning("§2002:6.3.1"),
          "reads ISO, a comma, Format n and p<n> as spellings")

    def call(y2002: str | None, y2014: str | None, line: int = 1) -> Call:
        return Call("p.cs", line, "Cite", "§1985:VI.1", "§2023:14.9.1.3 SR1", y2002, y2014)

    r, two, four = "§2023:14.9.1.3 SR1", "§2002:14.8.1.2 SR1", "§2014:14.9.1.2 SR1"
    chains = {2002: ({r: two}, {}), 2014: ({r: four}, {})}
    none = {2002: ({}, {}), 2014: ({}, {})}

    def kinds(calls, ch, listed=()):
        return sorted(f[0] for f in findings(calls, ch, list(listed)))

    wrong = "§2002:14.8.1.2 SR2"
    entry = {"rule": r, "edition": 2002, "citations": [wrong], "reason": "planted"}
    check(kinds([call(two, four), call(None, None)], chains) == [], "is silent on the chain's counterparts and on null")
    check(kinds([call(wrong, four)], chains) == ["AGREEMENT-CHAIN"], "fires where a slot differs from the chain")
    check(kinds([call(wrong, four)], chains, [entry]) == [], "is silent on a listed difference")
    check(kinds([call(two, four)], chains, [entry]) == ["AGREEMENT-STALE"], "fires on an entry no site uses")
    check(kinds([call(two, four), call(wrong, four, 2)], none) == ["AGREEMENT-SITES"] * 2
          and kinds([call(two, four), call(None, four, 2)], none) == ["AGREEMENT-SITES"] * 2
          and kinds([call(two, four), call(two + " Format 1", four, 2)], none) == [],
          "fires where the sites of one rule disagree, a missing counterpart among them")
    check(kinds([call(two, None)], none) == ["AGREEMENT-EDITION"],
          "fires on a null 2014 slot, which prints the 2002 citation at COBOL-2014")
    absent = Call("p.cs", 3, "CiteFrom2014", "§1985:VI.1", r, four, four)
    check([arm_call("a.json", {"y1985": None, "later": r, "y2002": first, "y2014": four}).method for first in (two, four)] == ["Cite", "CiteFrom2014"]
          and kinds([arm_call("a.json", {"y1985": None, "later": r, "y2002": wrong, "y2014": four})], chains) == ["AGREEMENT-CHAIN"],
          "reads the slots of a diagnostic arm as a call's")
    check(kinds([call(two, four), absent], chains) == ["AGREEMENT-CHAIN"]
          and kinds([call(two, four), absent], chains, [dict(entry, citations=[""])]) == [],
          "reads a From2014 call as naming no COBOL-2002 rule, and accepts that only where listed")
    return ok
