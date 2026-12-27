"""runtime_texts.py — THE MESSAGES THE RUNTIME WRITES, read from the statements that write them.

A run-time message stands where the condition is detected (`RaiseIfEnabled(CheckedCondition.RangePtr, $"SET {what}: ...")`), so
the source of WiseOwl.Cobol.Runtime is the one table of them. `texts` reads it with the build tooling's C# lexer and gives each
message as a reader of it can know it: its fixed words, with `<name>` where the runtime puts a value. `ref_runtime.py` prints
them, and its freshness check makes a changed message a stale page.
"""
from __future__ import annotations

import re
import sys
from collections.abc import Iterator
from dataclasses import dataclass
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for csharp_lexer
import csharp_lexer  # noqa: E402

RUNTIME = "src/WiseOwl.Cobol.Runtime"

#: The calls that take a message and name its condition by what they are, not by an argument.
NAMED_BY_CALL = {
    "ArgumentError": "EC-ARGUMENT-FUNCTION", "ArgumentErrorZeroLength": "EC-ARGUMENT-FUNCTION",
    "ArgumentErrorSpaces": "EC-ARGUMENT-FUNCTION", "ArgumentFunctionViolation": "EC-ARGUMENT-FUNCTION",
    "ReturnedValueError": "EC-ARGUMENT-FUNCTION", "ReturnedValueConversionError": "EC-DATA-CONVERSION",
    "RefModViolation": "EC-BOUND-REF-MOD", "PerformVaryingIndexError": "EC-RANGE-PERFORM-VARYING",
    "OrderNotSupported": "EC-ORDER-NOT-SUPPORTED", "CobolSizeError.Overflow": "EC-SIZE-OVERFLOW", "Overflow": "EC-SIZE-OVERFLOW",
    "Underflow": "EC-SIZE-UNDERFLOW", "Truncation": "EC-SIZE-TRUNCATION", "Exponentiation": "EC-SIZE-EXPONENTIATION",
    "ZeroDivide": "EC-SIZE-ZERO-DIVIDE",
}
#: The stops of the run unit that name no exception condition.
STOPS = ("CobolImplementorFatalException",)
#: The reports that stop nothing.
REPORTS = ("RunUnitReport.Write",)
#: The one shape of a setting that cannot be read (`EnvironmentSetting.Unreadable`): variable, value, what it accepts, what unsetting gives.
SETTINGS = ("EnvironmentSetting.Unreadable", "Unreadable")
#: The reader of an on/off setting, whose message (`<variable>='<value>' is not ...`) is EnvironmentSetting's own.
SWITCH = "EnvironmentSetting.Switch"

_CALL = re.compile(r"(?:\b(?P<owner>[A-Z]\w*)\.)?\b(?P<name>[A-Z]\w*|new)\s*\(")
_CONDITION = re.compile(r"\bCheckedCondition\.(\w+)")
#: The size error conditions, which the runtime names by the catalog's constants.
_SIZE = re.compile(r"\bExceptionCatalog\.Size([A-Z]\w+)")
_NAME = re.compile(r'"(EC-[A-Z0-9-]+)"')
_CONST = re.compile(r"\bconst string (\w+) =")
_NUMBER = re.compile(r"\bconst (?:int|long) (\w+) = ([0-9_ *()L]+);")
#: The rule a message ends with, in parentheses or after a dash.
_RULE_TAIL = re.compile(r" — ISO §[^—]*(?: — EC-[A-Z-]+)?$| \(<(?:[a-z ]+ rule|statement)>\)$")
_RULE = re.compile(r"\s*(?:\((?:[^()]|\([^()]*\))*(?:§|docs/conformance|<rule>)(?:[^()]|\([^()]*\))*\)|— ISO §\S+(?: GR\S+)?)\s*$")
_MEMBER = re.compile(r"\b(\w+)\((?:[^()]|\([^()]*\))*\)\s*(?:=>|\{)")
_WORD = re.compile(r"[A-Z]+(?![a-z])|[A-Z]?[a-z0-9]+")


@dataclass(frozen=True)
class Text:
    """One message: the exception-name it is for (None for a stop or a report), the member that writes it, and its words."""
    condition: str | None
    call: str
    member: str
    text: str
    method: str = ""


def without_rule(text: str) -> str:
    """`text` without the citation it ends with."""
    text = _RULE_TAIL.sub("", text)
    while (shorter := _RULE.sub("", text)) != text:
        text = shorter
    return text


def condition_name(member: str) -> str:
    """`CheckedCondition.SortMergeActive` is EC-SORT-MERGE-ACTIVE."""
    return "EC-" + "-".join(w.upper() for w in _WORD.findall(member))


def _close(text: str, kinds: bytes, start: int, end: int) -> int:
    """The offset of the bracket that closes the one before `start`, in code outside every string."""
    depth = 1
    for i in range(start, end):
        if kinds[i] == csharp_lexer.CODE:
            depth += (text[i] in "([{") - (text[i] in ")]}")
            if depth == 0:
                return i
    return end


def _split(text: str, kinds: bytes, start: int, end: int, at: str) -> list[tuple[int, int]]:
    """The pieces of text[start:end] between the top-level `at` characters."""
    pieces, depth, begin = [], 0, start
    for i in range(start, end):
        if kinds[i] != csharp_lexer.CODE:
            continue
        depth += (text[i] in "([{") - (text[i] in ")]}")
        if depth == 0 and text[i] == at:
            pieces.append((begin, i))
            begin = i + 1
    return pieces + [(begin, end)]


def _arms(text: str, kinds: bytes, start: int, end: int) -> list[tuple[int, int]]:
    """The expressions a conditional expression chooses between (`a ? b : c ? d : e` gives b, d and e), or the expression itself."""
    condition = _split(text, kinds, start, end, "?")
    if len(condition) == 1 or text[condition[0][1] + 1] == "?":
        return [(start, end)]
    out = []
    for piece in condition[1:]:
        out += _split(text, kinds, *piece, ":")
    return [arm for arm in out if '"' in text[arm[0]:arm[1]]]


def _value(expression: str) -> str:
    """What a reader calls the value of `expression`: `<lowest line>` for `LowestLine(group)`."""
    literals = [s for s in re.findall(r'"([^"{}]*)"', expression) if s.strip()]
    if "EditionRule(" in expression and literals:
        return literals[-1]   # the rule of the edition in force; the page cites the 2023 one
    if re.search(r"\?| switch\b", expression) and literals and all("$" not in s for s in literals):
        return "|".join(dict.fromkeys(literals))
    bare = re.sub(r"\([^()]*(?:\([^()]*\)[^()]*)*\)|\[[^\]]*\]|\"[^\"]*\"", "", expression.split(" is ")[0])
    names = [n for n in re.findall(r"[A-Za-z_]\w*", bare) if n not in ("Name", "ToString", "Length", "Value", "FullName", "this", "Message")]
    if expression.strip().endswith(".Message") or expression.strip() in ("e", "x"):
        return "<reason>"
    if expression.strip() in ("detail", "what"):
        return "<statement>"
    if not names:
        return "<name>" if "ame" in expression else "<value>"
    words = [w.lower() for w in _WORD.findall(names[-1].strip("_"))]
    if words and words[0] in ("get", "s") and len(words) > 1:
        words = words[1:]
    if words[-1:] == ["of"]:
        words = words[:-1]
    return "<" + " ".join(words) + ">"


def _number(expression: str, constants: dict[str, str]) -> str:
    """`expression` with the file's numeric constants worked out, when nothing else is in it."""
    written = re.sub(r"[A-Za-z_]\w*", lambda m: constants.get(m.group(), m.group()), expression)
    return str(eval(written.replace("/", "//"), {"__builtins__": {}})) if re.fullmatch(r"[0-9 ()*/+-]+", written) else expression  # noqa: S307


def _literal(text: str, start: int, end: int, constants: dict[str, str]) -> str:
    """The words of one string literal, each interpolation as `_value` (or a constant of the file) names it."""
    opening = csharp_lexer.STRING_START_RE.match(text, start)
    assert opening is not None
    body = text[opening.end():end - 1]
    if "$" not in opening.group():
        return body.replace('\\"', '"').replace("\\\\", "\\")
    out, i = [], 0
    while i < len(body):
        c = body[i]
        if c in "{}" and body[i:i + 2] == c * 2:
            out.append(c)
            i += 2
        elif c == "{":
            depth, j, quoted = 1, i + 1, False
            while j < len(body) and depth:
                quoted ^= body[j] == '"'
                if not quoted:
                    depth += (body[j] in "{(") - (body[j] in "})")
                j += 1
            hole = _number(re.sub(r":[A-Z]\d*$", "", body[i + 1:j - 1].strip()), constants)
            out.append(hole if hole.isdigit() else constants.get(hole, "") or _value(hole))
            i = j
        elif c == "\\" and i + 1 < len(body):
            out.append({"n": " ", "t": " "}.get(body[i + 1], body[i + 1]))
            i += 2
        else:
            out.append(c)
            i += 1
    return "".join(out)


def _expression(text: str, kinds: bytes, start: int, end: int, constants: dict[str, str]) -> tuple[str, bool]:
    """The words of a string expression, a concatenation of literals and values, and whether it holds a literal of its own."""
    out, literal = [], False
    for begin, stop in _split(text, kinds, start, end, "+"):
        term = text[begin:stop]
        lead = len(term) - len(re.sub(r"\A(?:\s|//[^\n]*\n)+", "", term))
        begin += lead
        term = re.sub(r"\s*(?://[^\n]*)?\s*\Z", "", text[begin:stop])
        if csharp_lexer.STRING_START_RE.match(term) and term.endswith('"') and " ? " not in term.split('"')[0]:
            out.append(_literal(text, begin, begin + len(term), constants))
            literal = True
        elif (value := _local(text, kinds, begin, begin, begin + len(term))) != (begin, begin + len(term)) and value[1] < begin:
            words, own = _expression(text, kinds, *value, constants)
            out.append(words)
            literal |= own
        else:
            out.append(constants.get(term.rpartition(".")[2], "") or _value(term))
    return "".join(out), literal


def _constants(text: str, kinds: bytes) -> dict[str, str]:
    out = {m.group(1): m.group(2).replace("_", "").replace("L", "").strip() for m in _NUMBER.finditer(text)}
    for m in _CONST.finditer(text):
        end = text.find(";", m.end())
        while end != -1 and kinds[end] != csharp_lexer.CODE:
            end = text.find(";", end + 1)
        words, literal = _expression(text, kinds, m.end(), end, out)
        if literal:
            out[m.group(1)] = words
    return out


def _local(text: str, kinds: bytes, before: int, start: int, end: int) -> tuple[int, int]:
    """The expression text[start:end], or the value of the local variable it names, set in the member before `before`."""
    if (name := text[start:end].strip()).isidentifier():
        for m in reversed(list(re.finditer(rf"\bstring {name} = ", text[:before]))):
            if "\n    }" not in text[m.end():before]:   # the end of a member
                stop = m.end()
                while text[stop] != ";" or kinds[stop] != csharp_lexer.CODE:
                    stop += 1
                return m.end(), stop
    return start, end


def _endings(member: str, text: str, kinds: bytes, constants: dict[str, str]) -> Iterator[Text]:
    """What the report of an abnormal termination says of a fault of .NET's own (`ProgramTable.EndingText`)."""
    if (m := re.search(r"\bstring EndingText\([^)]*\) =>", text)) is not None:
        for arm in _arms(text, kinds, m.end(), text.index(";", m.end())):
            yield Text(None, "EndingText", member, _expression(text, kinds, *arm, constants)[0], "EndingText")


def file_texts(member: str, text: str) -> Iterator[Text]:
    """The messages of one source file, in its order."""
    lexed = csharp_lexer.lex(text)
    kinds = lexed.kinds
    constants = _constants(text, kinds)
    yield from _endings(member, text, kinds, constants)
    for m in _CALL.finditer(text):
        if kinds[m.start()] != csharp_lexer.CODE:
            continue
        close = _close(text, kinds, m.end(), len(text))
        arguments = _split(text, kinds, m.end(), close, ",")
        written = text[m.end():close]
        name = m["name"]
        call = f"{m['owner']}.{name}" if m["owner"] else name
        if call in SETTINGS and len(arguments) == 4 and not written.startswith("string "):
            condition = None
        elif call == SWITCH:
            yield Text(None, call, member, _expression(text, kinds, *arguments[0], constants)[0], arguments_of(written, "whenUnset"))
            continue
        elif call in REPORTS or name in STOPS:
            condition = None
        elif (checked := _CONDITION.match(written.strip())) is not None:
            condition = condition_name(checked.group(1))
        elif name == "new" and (size := _SIZE.search(written)) is not None:
            condition = condition_name("Size" + size.group(1))
        elif name in ("CobolCallException", "CobolFatalException"):
            named = [_NAME.fullmatch(text[a:b].strip().rpartition("?? ")[2]) for a, b in arguments]
            condition = next((n.group(1) for n in named if n), None)
            if condition is None and name == "CobolCallException":   # the caller's name, or the constructor's own
                condition = "EC-PROGRAM-NOT-FOUND" if len(arguments) > 1 else "EC-PROGRAM-IMP"
            if condition is None:
                continue
        elif name in NAMED_BY_CALL and (name not in ("Overflow", "Underflow", "Truncation", "Exponentiation", "ZeroDivide")
                                        or m["owner"] == "CobolSizeError" or member == "CobolSizeError"):
            condition = NAMED_BY_CALL[name]
        else:
            continue
        if call in SETTINGS:
            words = [_expression(text, kinds, *_arms(text, kinds, a, b)[0], constants)[0] for a, b in arguments]
            yield Text(None, call, member, f"{words[0]}='<value>' is not {words[2]}; unset it to {words[3]}")
            continue
        for a, b in arguments:
            arms = [_expression(text, kinds, *arm, constants) for arm in _arms(text, kinds, a, b)]
            words = [re.sub(r"\s+", " ", w).strip() for w, literal in arms if literal and " " in w.strip()]
            if words:
                method = "" if condition else [g.group(1) for g in _MEMBER.finditer(text, 0, m.start())][-1:]
                yield from (Text(condition, call, member, w, "".join(method)) for w in words if not w.startswith("internal:"))
                break


def arguments_of(written: str, name: str) -> str:
    """The value of the named argument `name` in the arguments `written`."""
    return "".join(re.findall(rf"\b{name}: (\w+)", written)[:1])


def texts(root: Path) -> list[Text]:
    out: list[Text] = []
    for path in sorted((root / RUNTIME).rglob("*.cs")):
        if not {"bin", "obj"} & set(path.relative_to(root / RUNTIME).parts):
            out += file_texts(path.stem, path.read_text(encoding="utf-8"))
    pattern = next(t.text for t in out if t.text.startswith("<variable>="))   # what EnvironmentSetting.Switch says of a value
    said = pattern.split("; unset")[0]
    out = [Text(None, SETTINGS[0], t.member, f"{said}; unset it to leave it {'on' if t.method == 'true' else 'off'}".replace("<variable>", t.text))
           if t.call == SWITCH else t for t in out if t.text != pattern]
    return list(dict.fromkeys(out))
