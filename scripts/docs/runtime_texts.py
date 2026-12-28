"""runtime_texts.py — EVERY MESSAGE A COMPILED PROGRAM CAN WRITE, read from the statements that write it.

A run-time message stands where the condition is detected (`RaiseIfEnabled(CheckedCondition.RangePtr, $"SET {what}: ...")`), in the
runtime or, as a constant of the compiled program, in the compiler's lowering, so those two sources are the one table of them.
`read` follows each call that ends in a report: the calls that raise a condition or stop the run unit, the members that only hand
their caller's text on to one (`RefModViolation(string detail)`), and the exceptions whose message one of them reports. It gives
each message as a reader of it can know it, its fixed words with `<name>` where a value goes, one for each alternative
(`csharp_strings`), and it names every report it cannot read. `ref_runtime.py` prints the messages and refuses the others, so a
message cannot reach a user without standing on the page.
"""
from __future__ import annotations

import re
from collections import defaultdict
from collections.abc import Iterator
from dataclasses import dataclass, field
from pathlib import Path

from csharp_strings import LISTED, Shared, Source, Span, words_of

RUNTIME, LOWERING = "src/WiseOwl.Cobol.Runtime", "src/WiseOwl.Cobol.Lowering"

#: The stop of the run unit that names no exception condition.
STOP = "CobolImplementorFatalException"
#: The reports that stop nothing: `Console.Error.WriteLine` and the runtime's own writer to it.
REPORTS = ("RunUnitReport.Write", "Error.WriteLine")
#: The one shape of a setting that cannot be read (`EnvironmentSetting.Unreadable`): variable, value, what it accepts, what unsetting gives.
SETTING = "Unreadable"
#: The reader of an on/off setting, whose message (`<variable>='<value>' is not ...`) is EnvironmentSetting's own.
SWITCH = "EnvironmentSetting.Switch"
#: A message the lowering makes a constant of the program, or one the runtime writes for the condition its caller names.
PROGRAM = "program"
#: The member that reports the message of another program part's exception, whose texts `_settings` reads where they are written.
_READ_ELSEWHERE = ("CollationRuntime.CacheConfigurationFromEnvironment",)
#: The calls whose first argument is a condition and that report nothing.
_ASKS = ("SetChecking", "IsChecked", "Of", "UncheckedAbort")

_CALL = re.compile(r"(?:\b(?P<owner>[A-Z]\w*)\.)?\b(?P<name>new [A-Z]\w*|[A-Z]\w*|new)\s*\(")
_CONDITION = re.compile(r"\s*CheckedCondition\.(\w+)\s*\Z")
#: The size error conditions, which the runtime names by the catalog's constants.
_SIZE = re.compile(r"\bExceptionCatalog\.Size([A-Z]\w+)")
_NAME = re.compile(r'"(EC-[A-Z0-9-]+)"')
_EMITTED = re.compile(r"\bb\.(?:Concat|Constant)\(")
_EMITTED_CONDITION = re.compile(r"\bRaiseIfEnabled\(b, CheckedCondition\.(\w+),\s*\Z")
#: What stands before `new(`: the member that makes the exception it returns.
_RETURNS = re.compile(r"\b(Cobol\w+Exception) \w+\([^()]*\) =>\s*\Z")
#: What stands before the name of a member that is declared, not called.
_DECLARES = re.compile(r"\b(?!return\b|throw\b|else\b|await\b)(?:void|string|bool|int|long|[A-Z][\w.]*)(?:<[^<>()]*>)?\??\s+\Z")
#: The rule a message ends with, in parentheses or after a dash.
_RULE_TAIL = re.compile(r" — ISO §[^—]*(?: — EC-[A-Z-]+)?$| \(<(?:[a-z ]+ rule|rule|not found|resources|recursive call|pointer null|by match rule)>\)$")
_RULE = re.compile(r"\s*(?:\((?:ISO |by )?(?:§|Wise Owl COBOL's conformance statement|<rule>|<clause>, §)(?:[^()]|\([^()]*\))*\)|\(ISO §[^()]* [a-z]\)[^()]*(?:\)[^()]*)?\)|— ISO §\S+(?: GR\S+)?)\s*$")


#: A rule the message takes from a table of the editions' rules: `(ISO <by reference>; <type equivalence>)`.
_RULE_NAMED = re.compile(r' \(ISO <[^>]*>(?:; <[^>]*>| rule \d+|,? "Additionally" \w\)(?: / \w\))?)*\)| \(ISO <[^:]*\)$')

#: A rule with words after it.
_RULE_INSIDE = re.compile(r" \(ISO §[^()]*(?<! [a-z])\)")


@dataclass(frozen=True)
class Text:
    """One message: the exception-name it is for (None for a stop or a report), the call and the file that write it, its words, and,
    for a report, the member."""
    condition: str | None
    call: str
    file: str
    text: str
    member: str = ""


@dataclass
class Reading:
    """The messages, the calls that report one the reader cannot work out, and the reasons a message gives where they are too many to
    stand in it."""
    texts: list[Text] = field(default_factory=list)
    unread: list[str] = field(default_factory=list)
    reasons: list[str] = field(default_factory=list)


@dataclass(frozen=True)
class _Report:
    """A call that ends in a report: its name (`new T` for an exception), the file its member stands in, which argument is the
    message, the condition, and the call the report ends in."""
    name: str
    file: str | None
    message: int
    condition: str | None
    call: str


def without_rule(text: str) -> str:
    """`text` without the citation it ends with, and without the rules it names by a value."""
    text = _RULE_TAIL.sub("", _RULE_NAMED.sub("", text))
    text = _RULE_INSIDE.sub("", text)
    while (shorter := _RULE.sub("", text)) != text:
        text = shorter
    return text + ")" * (text.count("(") > text.count(")"))   # a rule inside the last parentheses


def condition_name(member: str) -> str:
    """`CheckedCondition.SortMergeActive` is EC-SORT-MERGE-ACTIVE."""
    return "EC-" + "-".join(w.upper() for w in words_of(member))


def is_sentence(text: str) -> bool:
    """Whether `text` says something of its own beside the values in it."""
    return " " in text and len(re.findall(r"[A-Za-z]+", re.sub(r"<[a-z][a-z0-9, ]*>", "", without_rule(text)))) >= 3


def sources(root: Path, project: str) -> list[Source]:
    shared = Shared()
    return [Source(p.stem, p.read_text(encoding="utf-8-sig"), shared) for p in sorted((root / project).rglob("*.cs"))
            if not {"bin", "obj"} & set(p.relative_to(root / project).parts)]


def _primary(name: str, owner: str | None, arguments: list[Span]) -> _Report | None:
    """The report the call of `name` is by itself, when it is one."""
    call = f"{owner}.{name}" if owner else name
    if call in REPORTS:
        return _Report(name, None, 0, None, call)
    if name == f"new {STOP}":
        return _Report(name, None, 0, None, STOP)
    if name not in _ASKS and len(arguments) > 1 and (checked := _CONDITION.match(arguments[0].written)) is not None:
        return _Report(name, None, 1, condition_name(checked.group(1)), name)
    if name == "new" and len(arguments) == 2 and (size := _SIZE.search(arguments[1].written)) is not None:
        return _Report(name, None, 0, condition_name("Size" + size.group(1)), "CobolSizeError")
    if name in ("new CobolCallException", "new CobolFatalException"):
        named = next((n.group(1) for a in arguments if (n := _NAME.fullmatch(a.written.strip().rpartition("?? ")[2]))), None)
        if name == "new CobolFatalException":
            return _Report(name, None, 1, named, "CobolFatalException" if named else PROGRAM)
        return _Report(name, None, 0, named or ("EC-PROGRAM-NOT-FOUND" if len(arguments) > 1 else "EC-PROGRAM-IMP"), "CobolCallException")
    return None


def _calls(source: Source, handed_on: dict[str, list[_Report]]) -> Iterator[tuple[_Report, Span, int]]:
    """Each report of one file, its message, and where it stands."""
    for m in _CALL.finditer(source.text):
        if not source.is_code(m.start()):
            continue
        name = m["name"]
        if name == "new" and (made := _RETURNS.search(source.text, max(0, m.start() - 300), m.start())) is not None:
            name = f"new {made.group(1)}"
        if not name.startswith("new") and m["owner"] is None and _DECLARES.search(source.text, max(0, m.start() - 60), m.start()):
            continue
        known = [r for r in handed_on.get(name, []) if r.file in (None, m["owner"]) or m["owner"] is None and (r.file == source.stem or source.text[m.start() - 1] == ".")
                 or m["owner"] is not None and m["owner"] not in source.stems]
        if not known and name not in ("new", f"new {STOP}", "new CobolCallException", "new CobolFatalException") and "CheckedCondition." not in source.text[m.end():m.end() + 24] \
                and f"{m['owner']}.{name}" not in REPORTS:
            continue
        arguments = source.split(m.end(), source.close(m.end()), ",")
        for r in [found] if (found := _primary(name, m["owner"], arguments)) else known:
            named = next((a for a in arguments if re.match(r"\s*(?:message|detail): ", a.written)), None)
            message = Span(source, named.start + named.written.index(":") + 1, named.end) if named else arguments[r.message] if r.message < len(arguments) else None
            if message is not None and message.written.strip():
                yield r, message, m.start()


def _hands_on(source: Source, report: _Report, message: Span, at: int, exceptions: set[str]) -> _Report | None:
    """The member or the exception whose text `message` is, when it is not a text of this call: a parameter of the member that
    holds the call, or the message of an exception of the runtime."""
    written = message.written.strip()
    name, parameters = source.member_at(at)
    if (only := re.match(r"\$\"\{(\w+)\} \(ISO ", written)) is not None:   # the text with the rule it is reported under
        written = only.group(1)
    if written in parameters:
        return _Report(name, source.stem, parameters.index(written), report.condition, report.call)
    if (thrown := re.fullmatch(r"(\w+)\.Message", written)) is not None:
        caught = re.findall(rf"\b(?:catch \(|is )(\w+) {thrown.group(1)}\b", source.text[:at])
        if caught and caught[-1] in exceptions:
            return _Report(f"new {caught[-1]}", None, 0, report.condition, report.call)
    return None


def runtime_texts(files: list[Source]) -> Reading:
    """The messages of the runtime's own statements."""
    exceptions = {m for s in files for m in re.findall(r"\bclass (\w+Exception)\b", s.text)}
    handed_on: dict[str, list[_Report]] = defaultdict(list)
    while True:   # a member that hands a text on makes each of its callers a report
        found = {h for s in files for r, message, at in _calls(s, handed_on) if (h := _hands_on(s, r, message, at, exceptions)) is not None}
        new = [h for h in sorted(found, key=str) if h not in handed_on[h.name]]
        if not new:
            break
        for h in new:
            handed_on[h.name].append(h)
    out = Reading()
    for s in files:
        out.texts += _settings(s)
        for r, message, at in _calls(s, handed_on):
            if _hands_on(s, r, message, at, exceptions) is not None or s.stem in ("RunUnitReport", "EnvironmentSetting"):   # the writer itself, and the pattern `_settings` reads
                continue
            member = s.member_at(at)[0]
            if message.written.startswith("AbnormalTerminationReport("):   # the ending's own message, or what is said of a fault of .NET
                spans = next(spans for stem, spans in s.shared.members["EndingText"] if stem == s.stem)
                out.texts += [Text(None, STOP, s.stem, a) for span in spans for a in s.alternatives(span) if is_sentence(a)]
                continue
            said = [text for a in s.alternatives(message) if _says_something(text := " ".join(a.split()))]
            out.texts += [Text(r.condition, r.call, s.stem, a, member if r.call in REPORTS else "") for a in said if not a.startswith("internal:")]
            if not said and f"{s.stem}.{member}" not in _READ_ELSEWHERE:
                out.unread.append(f"{s.stem}.{member}: {' '.join(message.written.split())[:120]}")
    out.reasons = [reason for r in files[0].shared.reasons if is_sentence(reason := " ".join(r.split()))]
    return out


def _says_something(text: str) -> bool:
    """Whether a user learns something from `text` beside the values in it."""
    return LISTED in text or re.search(r"[A-Za-z]{3}", re.sub(r"<[^>]*>", "", without_rule(text))) is not None


def _settings(source: Source) -> Iterator[Text]:
    """What the reader of a setting says of a value it cannot read."""
    for m in _CALL.finditer(source.text):
        call = f"{m['owner']}.{m['name']}" if m["owner"] else m["name"]
        if not source.is_code(m.start()) or call != SWITCH and m["name"] != SETTING:
            continue
        arguments = source.split(m.end(), source.close(m.end()), ",")
        if arguments[0].written.startswith("string ") or call != SWITCH and len(arguments) != 4:   # its declaration, or another type's member
            continue
        variable = source.alternatives(arguments[0])[0]
        if call == SWITCH:
            yield Text(None, SWITCH, source.stem, variable, "on" if re.search(r"\bwhenUnset: true\b", " ".join(a.written for a in arguments)) else "off")
            continue
        accepted, unset = source.alternatives(arguments[2])[0], source.alternatives(arguments[3])[0]
        yield Text(None, SETTING, source.stem, f"{variable}='<value>' is not {accepted}; unset it to {unset}")


def _switches(texts: list[Text]) -> list[Text]:
    """`texts` with what EnvironmentSetting.Switch says of each on/off setting in the place of its pattern."""
    pattern = next((t for t in texts if t.call == SETTING and t.text.startswith("<variable>=")), None)
    said = pattern.text.split("; unset")[0] if pattern else ""
    return [Text(None, SETTING, t.file, f"{said}; unset it to leave it {t.member}".replace("<variable>", t.text)) if t.call == SWITCH else t
            for t in texts if t is not pattern]


def program_texts(files: list[Source]) -> list[Text]:
    """The sentences the compiler writes into a program: the detail of a condition the generated code raises itself."""
    out = []
    for s in files:
        end = 0
        for m in _EMITTED.finditer(s.text):
            if m.start() < end or not s.is_code(m.start()):
                continue
            end = s.close(m.end())
            raised = _EMITTED_CONDITION.search(s.text, max(0, m.start() - 120), m.start())
            out += [Text(condition_name(raised.group(1)) if raised else None, PROGRAM, s.stem, re.sub(r"\s+", " ", a).strip())
                    for a in s.alternatives(Span(s, m.start() + 2, end + 1)) if is_sentence(a)]
    return out


def read(root: Path) -> Reading:
    """Every message of a compiled program, and the reports whose message the reader cannot work out."""
    out = runtime_texts(sources(root, RUNTIME))
    out.texts = list(dict.fromkeys([*_switches(out.texts), *program_texts(sources(root, LOWERING))]))
    return out
