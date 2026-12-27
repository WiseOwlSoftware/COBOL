"""csharp_strings.py — WHAT A C# STRING EXPRESSION SAYS, read from its source.

`Source.alternatives` gives every text a string expression can be: a conditional or a switch expression gives each of its arms, a
concatenation the products of its terms, a constant, a local variable or a string member its value, and a value known only at run time its name,
`<lowest line>` for `LowestLine(group)`. `runtime_texts` asks it for the messages of the runtime. The build tooling's C# lexer tells
code from strings and comments.
"""
from __future__ import annotations

import functools
import itertools
import re
import sys
from collections import defaultdict
from dataclasses import dataclass, field
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for csharp_lexer
import csharp_lexer  # noqa: E402

#: More texts than this of one message are not told apart: the value with the most alternatives is named.
MOST = 24
#: More alternatives than this of one value are named in the message and listed apart (`Shared.reasons`).
MOST_IN_A_HOLE = 6
LISTED = "<reason below>"
#: One text of an expression and the tests it stands under: `(test, 0)` when `test ? a : b` is a, `(test, 1)` when it is b.
Said = tuple[str, frozenset[tuple[str, int]]]
NO_CHOICE: frozenset[tuple[str, int]] = frozenset()

_WORD = re.compile(r"[A-Z]+(?![a-z])|[A-Z]?[a-z0-9]+")
_NUMBER = re.compile(r"\bconst (?:int|long) (\w+) = ([0-9_ *()L]+);")
#: A member whose value is a string (or an exception that a string makes): a constant, a static field or property, or a method.
_STRING_MEMBER = re.compile(r"\bstring\??\s+([A-Z]\w*)\s*(?:(\((?:[^()]|\([^()]*\))*\))\s*(=>|\{|where\b[^{=]*(?:=>|\{))|(=>|=(?!=)))")
_MEMBER = re.compile(r"(?<=[\w>?\])] )(?<!new )(?<!return )\b([A-Z]\w*)(?:<[^<>()]*>)?\((?P<parameters>(?:[^()]|\([^()]*\))*)\)\s*(?::\s*(?:base|this)\s*\((?:[^()]|\([^()]*\))*\)\s*)?(?:where [^{=]*)?(?:=>|\{)")
#: The emit tree's nodes that build a text in the compiled program.
_NODES = ("Concat", "Constant", "Conditional", "Coalesce")
_KEYWORDS = {"If", "For", "While", "Switch", "Using", "Lock", "Catch"}
#: Names a reader cannot take from the code, by the name the code has.
READS_AS = {
    "ArgumentConformance.First": "size", "first": "reason", "SortRunFile.what": "created or used", "ExceptionEngine.detail": "text of the condition", "ArgumentExceptions.detail": "text of the condition",
    "what": "statement", "detail": "statement", "st": "status", "file": "file name", "stmt": "statement", "e": "reason", "x": "reason", "s": "text",
    "why": "reason", "skew": "reason", "conflict": "reason", "unserved": "reason", "retwhy": "reason", "problem": "reason", "refusal": "reason",
    "violation": "reason", "describe": "description", "info": "exception name", "n": "number", "v": "value", "k": "number", "i": "number",
    "o": "value", "ec": "exception name", "name": "name", "call": "statement", "param": "statement", "shown": "value", "form": "name",
    "ch": "character", "fn": "function", "argname": "argument", "cap": "number", "r": "report", "c": "item", "h": "number", "yy": "year",
    "b": "value", "exp": "capacity", "expected": "capacity", "repl": "number", "pat": "number", "fromset": "number", "toset": "number",
    "collate": "locale", "external": "locale", "localetag": "locale", "other": "program", "describer": "program", "declaredname": "class",
    "written": "method", "asbinary64": "exponent", "cobolname": "name", "openmodeifopen": "open mode", "canonical": "picture", "image": "content",
    "args": "number", "formalcount": "number", "requiredcount": "number", "clausedifference": "difference", "selectfingerprint": "clauses",
    "notavailable": "module", "nameof": "class", "false": "item", "join": "clauses", "byreferenceclauses": "required", "arole": "item",
    "brole": "item", "itemrole": "item", "otherrole": "item", "CobolString.what": "item", "supply": "reason", "f": "fault", "errpos": "position",
    "sig": "digits", "exp10": "exponent", "variablelengthmatching": "the standard", "ArgumentConformance.Second": "size", "a": "description"
}


def words_of(identifier: str) -> list[str]:
    return [w.lower() for w in _WORD.findall(identifier)]


@dataclass(frozen=True)
class Span:
    """An expression: text[start:end] of a source file."""
    source: "Source"
    start: int
    end: int

    @property
    def written(self) -> str:
        return self.source.text[self.start:self.end]


@dataclass
class Shared:
    """What the files read together share: the files, their string members by name (each with its file and its values), and the
    alternatives of every value that has too many to stand in a message."""
    sources: list["Source"] = field(default_factory=list)
    members: dict[str, list[tuple[str, list[Span]]]] = field(default_factory=lambda: defaultdict(list))
    reasons: dict[str, None] = field(default_factory=dict)


@dataclass
class Source:
    """One C# file."""
    stem: str
    text: str
    shared: Shared = field(default_factory=Shared)

    @property
    def stems(self) -> set[str]:
        """The files with a string member."""
        return {stem for named in self.shared.members.values() for stem, _ in named}

    def __post_init__(self) -> None:
        self.shared.sources.append(self)
        self.kinds = csharp_lexer.lex(self.text).kinds
        self.numbers = {m.group(1): m.group(2).replace("_", "").replace("L", "").strip() for m in _NUMBER.finditer(self.text)}
        for m in _STRING_MEMBER.finditer(self.text):
            if self.is_code(m.start()) and (m.group(2) is not None or re.search(r"\b(?:const|static|public|internal|private)\b[^;{}()]*$", self.text[max(0, m.start() - 90):m.start()])):
                if (m.group(3) or "").endswith("{"):
                    self.shared.members[m.group(1)].append((self.stem, self.returns(m.end())))
                    continue
                first, *others = self.split(m.end(), self.until(m.end(), ";"), ",")   # `const string A = "...", B = "...";`
                self.shared.members[m.group(1)].append((self.stem, [first]))
                for other in others:
                    name, _, _ = other.written.partition("=")
                    self.shared.members[name.strip()].append((self.stem, [Span(self, other.start + len(name) + 1, other.end)]))

    # ── positions ───────────────────────────────────────────────────────────────────────────────────────────────────

    def is_code(self, at: int) -> bool:
        return self.kinds[at] == csharp_lexer.CODE

    def close(self, start: int) -> int:
        """The offset of the bracket that closes the one before `start`, in code outside every string."""
        depth = 1
        for i in range(start, len(self.text)):
            if self.is_code(i):
                depth += (self.text[i] in "([{") - (self.text[i] in ")]}")
                if depth == 0:
                    return i
        return len(self.text)

    def until(self, start: int, mark: str) -> int:
        """The offset of the next top-level `mark` after `start`, or of the bracket that closes around it."""
        depth = 0
        for i in range(start, len(self.text)):
            if self.is_code(i):
                if depth == 0 and self.text[i] == mark:
                    return i
                depth += (self.text[i] in "([{") - (self.text[i] in ")]}")
                if depth < 0:
                    return i
        return len(self.text)

    def split(self, start: int, end: int, at: str) -> list[Span]:
        """The pieces of text[start:end] between the top-level `at`."""
        pieces, depth, begin, i = [], 0, start, start
        while i < end:
            if self.is_code(i):
                depth += (self.text[i] in "([{") - (self.text[i] in ")]}")
                if depth == 0 and self.text.startswith(at, i):
                    pieces.append(Span(self, begin, i))
                    begin = i = i + len(at)
                    continue
            i += 1
        return [*pieces, Span(self, begin, end)]

    def returns(self, start: int) -> list[Span]:
        """The expressions a block that begins at `start` returns."""
        end = self.close(start)
        return [Span(self, m.end(), self.until(m.end(), ";")) for m in re.finditer(r"\breturn ", self.text[:end]) if m.start() >= start and self.is_code(m.start())]

    @functools.cached_property
    def _bodies(self) -> list[tuple[int, int, str, list[str]]]:
        """The start and end of each member's body, its name and its parameters' names, in the order they are declared."""
        out = []
        for m in _MEMBER.finditer(self.text):
            if self.is_code(m.start()) and m.group(1) not in _KEYWORDS:
                end = self.close(m.end()) if self.text[m.end() - 1] == "{" else self.until(m.end(), ";")
                parameters = [p.split("=")[0].split() for p in _top_level(m.group("parameters"))]
                out.append((m.end(), end, m.group(1), [p[-1] for p in parameters if p]))
        return out

    def member_at(self, at: int) -> tuple[str, list[str]]:
        """The innermost member whose body holds `at`: its name and its parameters' names."""
        return next(((name, parameters) for start, end, name, parameters in reversed(self._bodies) if start <= at <= end), ("", []))

    # ── what an expression says ─────────────────────────────────────────────────────────────────────────────────────

    def alternatives(self, span: Span) -> list[str]:
        """Every text `span` can be. A text that is one `<name>` is a value only the run knows."""
        return list(dict.fromkeys(said for said, _ in self._says(span, 0)))

    def _says(self, span: Span, depth: int) -> list[Said]:
        start, end = self._bare(span.start, span.end)
        if self.text[start:end].endswith("!"):
            end -= 1
        text = self.text[start:end]
        if text == "null":
            return []
        if depth > 16 or not text:
            return [(self._named(text), NO_CHOICE)]
        if text[0] == "(" and self.close(start + 1) == end - 1:
            return self._says(Span(self, start + 1, end - 1), depth)
        if (chosen := self._chosen(start, end)) is not None:
            test, arms = chosen
            out = [(said, choices | {(test, i)}) for i, arm in enumerate(arms) for said, choices in self._says(arm, depth + 1) if (test, 1 - i) not in choices]
            return out if test else [(said, choices - {("", i) for i in range(len(arms))}) for said, choices in out]
        terms = self.split(start, end, "+")
        if len(terms) > 1 and '"' not in text and re.search(r"[-*/%]|\.Length\b|\b\d+\Z", text):   # a sum of numbers
            return [("<number>", NO_CHOICE)]
        if len(terms) > 1:
            return _products([self._says(t, depth + 1) for t in terms])
        if csharp_lexer.STRING_START_RE.match(text) and text.endswith('"'):
            return self._literal(start, end, depth)
        return self._value(start, end, depth)

    def _bare(self, start: int, end: int) -> tuple[int, int]:
        """text[start:end] without the blanks and comments at its ends."""
        while start < end and (self.text[start].isspace() or self.kinds[start] == csharp_lexer.COMMENT):
            start += 1
        while start < end and (self.text[end - 1].isspace() or self.kinds[end - 1] == csharp_lexer.COMMENT):
            end -= 1
        return start, end

    def _chosen(self, start: int, end: int) -> tuple[str, list[Span]] | None:
        """The test and the arms of a conditional expression, or the arms of a switch or `??` expression, whose test is ""; None for
        another expression."""
        if (m := re.search(r"\bswitch\s*\{", self.text[start:end])) is not None and self.is_code(start + m.start()) and self.close(start + m.end()) == end - 1 \
                and len(self.split(start, start + m.start(), "?")) == 1:
            arms = [self.split(a.start, a.end, "=>") for a in self.split(start + m.end(), end - 1, ",") if a.written.strip()]
            return "", [Span(self, a[1].start, a[-1].end) for a in arms if len(a) > 1 and "throw " not in a[-1].written]
        coalesced = self.split(start, end, "??")
        if len(coalesced) > 1:
            return "", coalesced
        depth = 0
        for i in range(start, end):   # the first top-level `?` that is no null-conditional access
            if not self.is_code(i):
                continue
            depth += (self.text[i] in "([{") - (self.text[i] in ")]}")
            if depth == 0 and self.text[i] == "?" and self.text[i + 1] not in ".[":
                colon = self._colon(i + 1, end)
                return None if colon is None else (" ".join(self.text[start:i].split()), [Span(self, i + 1, colon), Span(self, colon + 1, end)])
        return None

    def _colon(self, start: int, end: int) -> int | None:
        """The `:` of the conditional whose first arm begins at `start`."""
        depth = pending = 0
        for i in range(start, end):
            if not self.is_code(i):
                continue
            depth += (self.text[i] in "([{") - (self.text[i] in ")]}")
            if depth == 0 and self.text[i] == "?" and self.text[i + 1] not in ".[?" and self.text[i - 1] != "?":
                pending += 1
            elif depth == 0 and self.text[i] == ":":
                if pending == 0:
                    return i
                pending -= 1
        return None

    def _value(self, start: int, end: int, depth: int) -> list[Said]:
        """What a name or a call says: the string it stands for, or its own name."""
        text = self.text[start:end]
        opened = next(i for i in range(end - 1, start - 1, -1) if self.text[i] == "(" and self.is_code(i) and self.close(i + 1) == end - 1) if text.endswith(")") else end
        call = re.fullmatch(r"(?:(?P<owner>.+)\.)?(?P<name>\w+)(?P<arguments>\(.*\))?", text, re.DOTALL) if opened == end else \
            re.fullmatch(rf"(?:(?P<owner>.+)\.)?(?P<name>\w+)(?P<arguments>\(.{{{end - opened - 1}}})", text, re.DOTALL)
        if call is None:
            return [(self._named(text), NO_CHOICE)]
        name = call["name"]
        if name in _NODES and call["arguments"] is not None and len(operands := self.split(start + text.index("(") + 1, end - 1, ",")) > 1:
            return self._node(name, operands, depth)
        if call["arguments"] is None and call["owner"] is None:
            if name in self.numbers:
                return [(_worked_out(self.numbers[name], self.numbers), NO_CHOICE)]
            if values := self._local(name, start):
                return [s for v in values for s in v.source._says(v, depth + 1)]
        said = [s for v in self._declared(call["owner"], name, call["arguments"] is not None) for s in v.source._says(v, depth + 1)]
        if not said or any(t and not re.search("[A-Za-z]{2}", re.sub("<[^>]*>", "", t)) for t, _ in said):
            return [(self._named(text), NO_CHOICE)]
        # what the member chooses stays in it, and an argument `test: true` has made the choice
        given = {(p, 1 if v == "true" else 0) for p, v in re.findall(r"\b(\w+): (true|false)\b", call["arguments"] or "")}
        handed_on = {p.strip() for p in (call["arguments"] or "()")[1:-1].split(",")}
        return [(t, frozenset(c for c in choices if c[0] in handed_on)) for t, choices in said if not given & choices]

    def _declared(self, owner: str | None, name: str, called: bool) -> list[Span]:
        """The values of the member `name` of the type `owner` (of this one, for None), or of the object `owner` is."""
        named = self.shared.members.get(name, [])
        last = (owner or self.stem.partition(".")[0]).rpartition(".")[2]
        found = [v for stem, values in named if stem.partition(".")[0] == last for v in values]
        others = [values for stem, values in named if stem != self.stem]
        return found or [v for values in others for v in values if called and owner and len(others) <= 3]

    def _node(self, name: str, operands: list[Span], depth: int) -> list[Said]:
        """What a node of the emit tree says when the compiled program runs it (`EmitBuilder`)."""
        if name == "Concat":
            return _products([self._says(o, depth + 1) for o in operands])
        said = [operands[1]] if name == "Constant" else operands[1:]   # a constant's type, a conditional's test, a value that has a text of its own
        return [s for o in said for s in self._says(o, depth + 1)]

    def _local(self, name: str, before: int) -> list[Span]:
        """The values of the local variable `name` in the member that holds `before`: what `string name = value;` and each later
        `name = value;` give it, what a pattern names, `value is { } name`, or what the member it is handed to as `out` assigns."""
        out = []
        sets = (rf"\b(?P<declared>string\??|var) {re.escape(name)} =\s|(?<![\w.] )\b{re.escape(name)} =\s|\bis (?:\{{ \}}|string) {re.escape(name)}\b"
                rf"|\bout string\?? {re.escape(name)}\b|\bforeach \(string {re.escape(name)} in \w+\.Select\(\w+ => ")
        for m in reversed(list(re.finditer(sets, self.text[:before]))):
            if not self.is_code(m.start()) or "\n    }" in self.text[m.end():before]:   # the end of a member
                continue
            if m.group().startswith("is "):
                return [Span(self, self._operand(m.start()), m.start())]
            if m.group().startswith("foreach "):
                return [Span(self, m.end(), self.close(m.end()))]
            if m.group().startswith("out "):
                return [Span(s, a.end(), s.until(a.end(), ";")) for s in self.shared.sources if re.search(rf"\bout string\?? {re.escape(name)}\)\s*\{{", s.text)
                        for a in re.finditer(rf"(?<![\w.] )\b{re.escape(name)} =\s", s.text) if s.is_code(a.start())]
            out.append(Span(self, m.end(), self.until(m.end(), ";")))
            if m["declared"]:
                return out[::-1]
        return []

    def _operand(self, end: int) -> int:
        """Where the operand that ends at `end` begins: after the bracket, comma or logical operator before it."""
        depth, i = 0, end - 1
        while i > 0:
            if self.is_code(i):
                depth += (self.text[i] in ")]}") - (self.text[i] in "([{")
                if depth < 0 or depth == 0 and (self.text[i] in ",;=" or self.text[i - 1:i + 1] in ("&&", "||", "=>")):
                    return i + 1
            i -= 1
        return 0

    def _literal(self, start: int, end: int, depth: int) -> list[Said]:
        """The texts of one string literal, each interpolation as what it can say."""
        text = self.text
        opening = csharp_lexer.STRING_START_RE.match(text, start)
        assert opening is not None
        i, stop = opening.end(), end - 1
        if "$" not in opening.group():
            return [(text[i:stop].replace('\\"', '"').replace("\\\\", "\\"), NO_CHOICE)]
        parts: list[list[Said]] = [[]]
        while i < stop:
            c = text[i]
            if c in "{}" and text[i:i + 2] == c * 2:
                parts.append([(c, NO_CHOICE)])
                i += 2
            elif c == "{":
                close = self._hole(i + 1, stop)
                parts.append(self._hole_says(i + 1, close, depth))
                i = close + 1
            elif c == "\\" and i + 1 < stop:
                parts.append([({"n": " ", "t": " "}.get(text[i + 1], text[i + 1]), NO_CHOICE)])
                i += 2
            else:
                parts.append([(c, NO_CHOICE)])
                i += 1
        return _products(parts)

    def _named(self, expression: str) -> str:
        return _named(expression, self.stem)

    def _hole(self, start: int, stop: int) -> int:
        """The `}` of the interpolation that begins at `start`."""
        depth, quoted, i = 0, False, start
        while i < stop:
            c = self.text[i]
            quoted ^= c == '"'
            if not quoted:
                if depth == 0 and c == "}":
                    return i
                depth += (c in "({[") - (c in ")}]")
            i += 1
        return stop

    def _hole_says(self, start: int, end: int, depth: int) -> list[Said]:
        written = re.sub(r":[A-Z]\d*$", "", self.text[start:end].strip())
        if (worked := _worked_out(written, self.numbers)).isdigit():
            return [(worked, NO_CHOICE)]
        if written.isidentifier() and (values := self._local(written, start)):
            said = [s for v in values for s in v.source._says(v, depth + 1)]
        else:   # the lexer marks a hole's strings apart, so the hole is read as a source of its own
            inner = Source.__new__(Source)
            inner.stem, inner.text, inner.shared, inner.numbers = self.stem, written, self.shared, self.numbers
            inner.kinds = csharp_lexer.lex(written).kinds
            said = inner._says(Span(inner, 0, len(written)), depth + 1)
        texts = list(dict.fromkeys(t for t, _ in said))
        said = [(t, c) for t, c in said if not (t.startswith("1 ") and any(re.fullmatch(rf"<[^>]*>{re.escape(t[1:])}s", other) for other in texts))]   # one, or many
        if len(texts) <= MOST_IN_A_HOLE:
            return said
        if sum(len(re.sub("<[^>]*>", "", t).split()) > 5 for t in texts) * 2 <= len(texts):   # not sentences
            return [(self._named(written), NO_CHOICE)]
        self.shared.reasons.update(dict.fromkeys(texts))
        return [(LISTED, NO_CHOICE)]


def _top_level(parameters: str) -> list[str]:
    out, depth, begin = [], 0, 0
    for i, c in enumerate(parameters):
        depth += (c in "([<{") - (c in ")]>}")
        if c == "," and depth == 0:
            out.append(parameters[begin:i])
            begin = i + 1
    return [p.strip() for p in [*out, parameters[begin:]] if p.strip()]


def _products(parts: list[list[Said]]) -> list[Said]:
    """Every concatenation of one text from each part, but for two that choose differently on one test; where they are too many, the
    part with the most is named."""
    parts = [p or [("", NO_CHOICE)] for p in parts]
    while True:
        out: list[Said] = [("", NO_CHOICE)]
        for part in parts:
            out = [(a + b, chosen | more) for a, chosen in out for b, more in part if not any((test, 1 - i) in more for test, i in chosen)]
            if len(out) > MOST:
                break
        else:
            return out
        widest = max(range(len(parts)), key=lambda i: len(parts[i]))
        parts[widest] = [("<detail>", NO_CHOICE)]


def _worked_out(expression: str, numbers: dict[str, str]) -> str:
    """`expression` with the file's numeric constants worked out, when nothing else is in it."""
    written = re.sub(r"[A-Za-z_]\w*", lambda m: numbers.get(m.group(), m.group()), expression)
    return str(eval(written.replace("/", "//"), {"__builtins__": {}})) if re.fullmatch(r"[0-9 ()*/+-]*[0-9)]", written) else expression  # noqa: S307


def _named(expression: str, file: str) -> str:
    """What a reader calls the value of `expression`: `<lowest line>` for `LowestLine(group)`."""
    expression = expression.strip()
    if expression.endswith(".Name"):
        return "<name>"
    if "Int32.ToString_" in expression:
        return "<number>"
    if expression.endswith(".Message"):
        return "<reason>"
    if (rule := re.search(r"EditionRule\(.*\"([^\"]*)\"\s*\)$", expression, re.DOTALL)) is not None:
        return rule.group(1)   # the rule of the edition in force; the page cites the 2023 one
    if (call := re.fullmatch(r"\w+(?:\.\w+)*\((?P<argument>[a-z]\w*)\)", expression)) is not None and re.match(r"(?:DiagnosticName|Shown|Show|Quote|Describe|Text|Name)\(", expression):
        expression = call["argument"]
    bare = re.sub(r"\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)|\[[^\]]*\]|\"[^\"]*\"", "", expression.split(" is ")[0])
    names = [n for n in re.findall(r"[A-Za-z_]\w*", bare) if n not in ("Name", "ToString", "Length", "Value", "FullName", "this", "Trim", "TrimEnd", "ToUpperInvariant", "ToLowerInvariant")]
    if not names:
        return "<name>" if "Name" in expression else "<value>"
    if len(names) > 1 and names[-1] in ("Count", "Positions", "Digits", "Scale"):
        return f"<{' '.join([*words_of(names[-2]), *words_of(names[-1])])}>"
    last = names[-1].strip("_")
    words = words_of(READS_AS.get(f"{file}.{last}", READS_AS.get(last.lower(), last))) or ["value"]
    if words[-1] == "violation":
        words = ["reason"]
    if words[0] == "get" and len(words) > 1:
        words = words[1:]
    if words[-1:] == ["of"] and len(words) > 1:
        words = words[:-1]
    return "<" + " ".join(words) + ">"
