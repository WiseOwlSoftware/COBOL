"""config.py — the formats of the conformance-suite harness's configuration (DESIGN-conformance-suite.md §4, §5).

Three records per compiler, each named for the compiler:

  adapters/<compiler>.json   HOW the harness drives the compiler: the compile, run and flag-mode command templates,
                             the edition map, the names of its own that a test's placeholders stand for, how a diagnostic's line is
                             read, how an ASSIGN name reaches a file, any limit on the file names the harness chooses,
                             the exit codes and the report by which the compiler says it crashed, the lines in which it speaks
                             of itself and not of the source, the exit statuses by which a run unit tells the operating system
                             how it ended, and optionally a Python hook that performs an operation itself.
  profiles/<compiler>.json   WHAT the compiler claims: the editions it supports, the Annex A.4 optional modules and
                             Annex A.3 processor-dependent elements it claims (each with its evidence), its value of
                             every Annex A.1 item whose values the standard enumerates, and the words it reserves
                             beyond the standard's (ISO 4.2.10 permits them), per edition.
  baselines/<compiler>/<edition>/<test id>.json
                             the compiler's recorded verdict of one test at one edition, `{"verdict": <verdict>}`,
                             written by `run.py --record-baseline` and read for the CHANGES report; a run reports its
                             CHANGES against them, and a verdict that differs from its recorded one for the worse (FAIL,
                             UNLOCATED or NO VERDICT, or a PASS lost) makes the run RED.

This module is their ONE loader and validator: `run.py` loads them (shape only, because a released suite carries no
inventory), and the generator's audit (`generate.py --check`, a gate audit) validates every one of them against what
only the repository knows: the editions, the annex names, the A.1 items and the tests of each suite.

ONE FILE PER TEST (§4). Every record a landing adds a test to is a directory holding one file per entry, so two branches
that add neighbouring tests add two files and plain git merges them: WiseOwl's refusals and compile options, the points
record, a compiler's baseline and measurement, and the status reads. `sidecar_key` and `sidecar_name` are the one rule
between an entry's key and its file's name, `load_sidecars` the one reader of such a directory and `write_sidecars` the one
writer.

Standard library only (§5): the harness runs wherever Python 3 does, z/OS included.
"""
from __future__ import annotations

import importlib.util
import json
import os
import re
from dataclasses import dataclass, field, replace
from pathlib import Path
from types import ModuleType
from typing import Any, Iterable, Mapping

import implementor_names  # this directory's: the placeholders an adapter supplies the compiler's names for

#: The five verdicts of §5. UNLOCATED (a diagnostic, and none at the marked line: decision 9) and NO VERDICT are each counted
#: on their own, never folded into PASS or FAIL.
PASS, FAIL, UNLOCATED, NOT_APPLICABLE, NO_VERDICT = "PASS", "FAIL", "UNLOCATED", "NOT APPLICABLE", "NO VERDICT"
VERDICTS = (PASS, FAIL, UNLOCATED, NOT_APPLICABLE, NO_VERDICT)

#: The operations an adapter performs (§5): compile and run an accepted test, compile a flagged test with the
#: standard-conformance warning mechanism invoked (§2023:4.2.2), and compile a test of an obsolete or archaic element with the
#: mechanism invoked that indicates its use (§1985:I.1.5.2.3; §2023:4.2.12, 4.2.13).
OPERATIONS = ("compile", "run", "flag", "elements")
#: The operations that are a compile of the test's source.
COMPILES = tuple(op for op in OPERATIONS if op != "run")
#: §3.2: the flag kinds of a test whose element the `elements` operation indicates.
ELEMENT_KINDS = ("obsolete", "archaic")
#: A placeholder of a command template: `{name}`.
PLACEHOLDER = re.compile(r"\{([a-z][a-z0-9-]*)\}")
#: The placeholders the harness fills for every test: the source file and program name it chose in the test's own
#: working directory, that directory, the adapter's spelling of the edition, and
#: the Python interpreter running the harness (for a compiler driven by a script).
BUILTIN_PLACEHOLDERS = frozenset({"source", "program", "work", "std", "python"})
#: The argument of a compile template that stands for the arguments of the test's reference format (`source-formats`), none or many.
FORMAT_OPTIONS = "{source-format}"
#: What a test can say of its reference format (§3.1): the form its text begins in, stated to the compiler, or `default`, a text in
#: fixed form of which nothing is stated to the compiler: "The default reference format of a compilation group is fixed form"
#: (§2023:7.3.24.3 GR2). The keys of an adapter's `source-formats`.
DEFAULT_FORMAT = "default"
SOURCE_FORMATS = ("fixed", "free", DEFAULT_FORMAT)
#: The two default locales of a run unit (§2023:8.2.1), the keys of a test's and of an adapter's `default-locales`.
DEFAULT_LOCALES = ("user", "system")
#: The placeholders of an ASSIGN mapping, per declared file: its base name without the extension, and its path.
ASSIGN_PLACEHOLDERS = frozenset({"name", "path"})
#: The argument of a compile or flag template that stands for the edition's own arguments (`edition-options`), none or many.
EDITION_OPTIONS = "{edition-options}"
#: The argument of a compile or flag template that stands for what a compilation asks of the external repository (`repository`),
#: none for a test that is one compilation.
REPOSITORY_OPTIONS = "{repository-options}"
#: The arguments of a compile template that stand for other arguments.
_OPTIONS = (EDITION_OPTIONS, FORMAT_OPTIONS, REPOSITORY_OPTIONS)
#: The two mechanisms the implementor provides (§2023:8.13 p3, p4): whether a compilation updates the external repository, and
#: whether it flags differences from the information there. The keys of an adapter's `repository` and of a step of a test's
#: `compilations`.
REPOSITORY_MECHANISMS = ("update", "check")
#: How a run unit ends, as it is indicated to the operating system (§3.2): `normal`, and `error`, the error termination of a
#: STOP or GOBACK with the ERROR phrase and the abnormal termination alike, since the text asks for an indication of each and
#: names no difference between the two. The value of a test's `termination` and the keys of an adapter's.
NORMAL_TERMINATION, ERROR_TERMINATION = "normal", "error"
TERMINATIONS = (NORMAL_TERMINATION, ERROR_TERMINATION)
#: The element a test of the indication requires: "The capability of indicating abnormal termination of the run unit is dependent on
#: the capabilities of the processor" (§2023:A.3 item 44).
TERMINATION_ELEMENT = "A.3-44"
NAME = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
ANNEX_NAME = re.compile(r"^(?:A\.4\.[0-9]+|A\.[13]-[0-9]+(?:-[a-z]+)?)$")
WORD = re.compile(r"^[A-Z0-9][A-Z0-9_-]*$")
ADAPTER_FIELDS = frozenset({"$comment", "compiler", "profile", "editions", "source-formats", "implementor-names",
                            "variables", "source-extension", "name-limit", *OPERATIONS, "diagnostic",
                            "crash-exit-codes", "crash-report", "compiler-remark", "environment", "assign", "hook", "compile-server", "edition-options",
                            "termination", "repository", "default-locales"})
PROFILE_FIELDS = frozenset({"$comment", "compiler", "editions", "modules", "elements", "constructs", "implementor-defined",
                            "extra-reserved-words", "versions", "versions-without"})
#: The directory of every compiler's baseline, under the suite: `baselines/<compiler>/<edition>/<test id>.json`.
BASELINES = "baselines"
NL = chr(10)


@dataclass(frozen=True)
class Adapter:
    compiler: str
    profile: str
    #: suite edition -> the compiler's spelling of it ({std}); an edition absent here is one the adapter cannot run.
    editions: dict[str, str]
    #: `fixed`, `free` and `default` (`SOURCE_FORMATS`) -> the arguments a compile gets where the template says `{source-format}`:
    #: those that state the form, and for `default` none, or, where the compiler's own default is not fixed form, those that ask for
    #: the standard's.
    source_formats: dict[str, tuple[str, ...]]
    #: placeholder -> the name of that kind the compiler accepts, which the harness writes over the placeholder in a test's
    #: staged source (§3.3; implementor_names.py); a placeholder absent here makes the tests that write it NOT APPLICABLE.
    implementor_names: dict[str, str]
    #: defaults of the adapter's own placeholders, each overridable on the command line (`run.py --set NAME=VALUE`).
    variables: dict[str, str]
    source_extension: str
    #: the longest base name the compiler accepts for the files the harness names (cobc refused long ones), or None.
    name_limit: int | None
    #: operation -> its argv template; None where the hook performs the operation.
    commands: dict[str, tuple[str, ...] | None]
    #: a diagnostic's line: a regular expression with a `line` group, and optionally a `file` group (a diagnostic
    #: whose file is not the test's source, such as a copybook's, is not the test's) and the `severity` and `code` groups
    #: two diagnostics at one place are told apart by (§3.2), and a compiler's own refusal is read by (scripts/spec/place_witnesses.py pins
    #: the code WiseOwl reports at a line).
    diagnostic: re.Pattern[str]
    #: exit codes that mean the compiler crashed (a negative code, a POSIX signal, always does).
    crash_exit_codes: frozenset[int]
    #: a line of a compile's output by which the compiler reports its own fault, whatever status it then exits with (a
    #: caught signal, an internal error): a compile with one cannot be judged, as a crash cannot. None: it prints none.
    crash_report: re.Pattern[str] | None
    #: a diagnostic in which the compiler speaks of itself and not of the source (a facility it has not implemented or not
    #: finished): it flags nothing, at the marked line or anywhere else (§3.2). None: it has none.
    compiler_remark: re.Pattern[str] | None
    #: environment variables set for every operation (templates over the placeholders).
    environment: dict[str, str]
    #: per declared file: environment variable template -> value template ({name}, {path}). Empty: an ASSIGN name is a
    #: file of the test's working directory, where the harness put every declared file.
    assign_environment: dict[str, str]
    hook: ModuleType | None
    path: Path
    #: the warm compile worker (§5), or None: one process that serves many compiles (see `CompileServer`).
    compile_server: "CompileServer | None" = None
    #: suite edition -> the arguments a compile of that edition gets where the template says `{edition-options}`: what makes
    #: the compiler do what that edition requires and its spelling of the edition alone does not.
    edition_options: dict[str, tuple[str, ...]] = field(default_factory=dict)
    #: how a run unit ended (`TERMINATIONS`) -> the exit statuses that indicate it, from the compiler's documentation or source;
    #: empty for a compiler whose profile does not claim TERMINATION_ELEMENT.
    termination: dict[str, frozenset[int]] = field(default_factory=dict)

    #: how the compiler makes the compilations of a test that is several, or None: such a test is NOT APPLICABLE to it.
    repository: "Repository | None" = None

    #: `user` and `system` -> the environment that makes a locale that default of a program's run (variable -> template over
    #: {locale}, the content of the literal that names it in a LOCALE clause), or None: a test that asks for its default locales
    #: (§3.1 `default-locales`) is NOT APPLICABLE to it.
    default_locales: dict[str, dict[str, str]] | None = None

    def locale_environment(self, asked: Mapping[str, str]) -> dict[str, str]:
        """The variables that give a run the default locales a test asks for (`user`, `system` -> a placeholder)."""
        assert self.default_locales is not None   # Profile.declines
        return {k: v.replace("{locale}", self.implementor_names[asked[which]][1:-1])
                for which, variables in self.default_locales.items() for k, v in variables.items()}

    def terminated(self, status: int | None) -> str | None:
        """How a run unit that ended with the exit status `status` says it ended, or None where the adapter reads neither from it."""
        return next((how for how, statuses in self.termination.items() if status in statuses), None)

    def arguments(self, op: str, edition: str, source_format: str, compilation: Mapping[str, Any] | None = None) -> tuple[str, ...] | None:
        """The operation's argv template at `edition`, its `{edition-options}` argument replaced by the edition's own, its
        `{source-format}` by those of `source_format` (`SOURCE_FORMATS`) and its `{repository-options}` by those of `compilation`, a step of the test's `compilations` (§3.1), or None. A step that names a
        file compiles a separate unit, with the command `repository` gives for one."""
        separate = compilation is not None and compilation["file"] is not None
        assert compilation is None or self.repository is not None  # Profile.declines: NOT APPLICABLE before any compile
        template = self.repository.compile if separate else self.commands[op]
        if template is None:
            return None
        own = {EDITION_OPTIONS: self.edition_options.get(edition, ()), FORMAT_OPTIONS: self.source_formats[source_format],
               REPOSITORY_OPTIONS: () if compilation is None else self.repository.options(compilation)}
        return tuple(b for a in template for b in own.get(a, (a,)))

    def placeholders(self) -> frozenset[str]:
        return BUILTIN_PLACEHOLDERS | frozenset(self.variables)


@dataclass(frozen=True)
class Repository:
    """How a compiler makes the compilations of a test that is several (§3.1 `compilations`): the implementor provides the two
    mechanisms and documents them (§2023:8.13 p3, p4; §2023:A.1 item 66), and the adapter names them. The repository is the
    test's own: every compilation runs in the test's working directory, which holds no information when the first begins."""

    #: the argv template that compiles a unit that is not the test's program, whose program is then found by the run unit.
    compile: tuple[str, ...]
    #: mechanism (`REPOSITORY_MECHANISMS`) -> on or off -> the arguments that ask for it.
    arguments: dict[str, dict[bool, tuple[str, ...]]]

    def options(self, compilation: Mapping[str, Any]) -> tuple[str, ...]:
        """The arguments of one compilation: what it asks of each mechanism, on or off."""
        return tuple(a for m in REPOSITORY_MECHANISMS for a in self.arguments[m][compilation[m]])


@dataclass(frozen=True)
class CompileServer:
    """A warm compile worker (kb/Work PB6808; DESIGN-conformance-suite.md §5): a process that reads one request per line
    on standard input and answers one per line on standard output, so a run pays a compiler's start-up cost once per
    worker instead of once per program. Protocol: a request is a JSON object `{"args": [...], "cwd": "...", "env":
    {...}}`, the argument list a cold start of the same operation would get after its program name, the directory it
    would run in and its whole environment; the answer is `{"exit": N, "stdout": "<base64>", "stderr": "<base64>"}`,
    what that cold process would have exited with and written."""

    #: the worker's argv template; its first word is the compiler's command, shared with every served operation.
    command: tuple[str, ...]
    #: the operations (of `COMPILES`) sent to the worker; `run` never is: a program runs as its own process.
    operations: tuple[str, ...]


@dataclass(frozen=True)
class Profile:
    compiler: str
    editions: tuple[str, ...]
    #: Annex A.4 module (`A.4.11`) -> the evidence for the claim.
    modules: dict[str, str]
    #: Annex A.3 element (`A.3-15`), or a form a test may assume (`A.1-159`, requires.ASSUMED) -> the
    #: evidence for the claim.
    elements: dict[str, str]
    #: Construct row (`communication-facility-removed-2014`) of an element some edition makes optional, which the 2023
    #: annexes do not name -> the evidence for the claim (§3.1; generate.optional_constructs).
    constructs: dict[str, str]
    #: Annex A.1 item -> the compiler's value of it (one the standard enumerates; implementor-defined.json).
    implementor_defined: dict[int, str]
    #: edition -> the words the compiler reserves there beyond the standard's (upper case).
    extra_reserved_words: dict[str, frozenset[str]]
    path: Path
    #: Release line (`3.3`: its development builds and its releases) -> the A.4 modules and A.3 elements a build of that line
    #: provides beyond the claims above, which are of the version the record is of, with the evidence measured on it.
    versions: dict[str, dict[str, str]] = field(default_factory=dict)
    #: Release line -> the claims above that a build of it does not meet, with the evidence measured on it.
    withdrawn: dict[str, dict[str, str]] = field(default_factory=dict)

    def at(self, version: str) -> "Profile":
        """The profile of another version of the compiler (`3.3-dev r5825`; empty for the record's own): the claims of its
        release line too, and none that the line withdraws."""
        m = re.match(r"\d+\.\d+(?!\d)", version)
        line = m.group() if m else ""
        gone = self.withdrawn.get(line, {})

        def met(claims: dict[str, str]) -> dict[str, str]:
            return {name: why for name, why in claims.items() if name not in gone}
        return replace(self, modules=met(self.modules), elements=met(self.elements) | self.versions.get(line, {}))

    def claims(self, name: str) -> bool:
        return name in self.modules or name in self.elements or name in self.constructs

    def declines(self, edition: str, entry: dict[str, Any], adapter: Adapter) -> str | None:
        """Why the test of the manifest `entry` at `edition` is NOT APPLICABLE to the compiler, or None when it applies
        (`adapter`: the names and the mechanisms the compiler has them by): the one reading of a test against a compiler's configuration, which `run.py` gives its verdict by and `measurements.misapplied` holds the
        recorded verdicts to."""
        if edition not in self.editions:
            return f"the {self.compiler} profile does not support {edition}"
        missing = [r for r in entry["requires"] if not self.claims(r)]
        if missing:
            return f"it requires {', '.join(missing)}, which the profile does not claim"
        unnamed = implementor_names.missing(entry.get("implementor-names", ()), adapter.implementor_names)
        if unnamed:
            return f"it writes {', '.join(unnamed)}, for which the adapter supplies no name of the compiler's (§3.3)"
        if "default-locales" in entry and adapter.default_locales is None:
            return "it asks for a user default and a system default locale, and the adapter does not say how a run gets them (§3.1)"
        if "compilations" in entry and adapter.repository is None:
            return "it is several compilations, and the adapter names no mechanism of the external repository (§3.1)"
        reserved = sorted(set(entry.get("words", ())) & self.extra_reserved_words.get(edition, frozenset()))
        if reserved:
            return f"it uses {', '.join(reserved)}, which the compiler reserves beyond the standard (ISO 4.2.10)"
        return None


# ── the hook's interface (an adapter's `hook`, §5) ──

@dataclass(frozen=True)
class Step:
    """What one process did: its exit code (None when it did not finish or did not start) and its output. A hook's
    operation returns one, or None to decline that one operation, which the adapter's own command then performs (run.py
    `operation`; an operation the adapter has no command for cannot be declined)."""

    returncode: int | None
    stdout: bytes = b""
    stderr: bytes = b""
    timed_out: bool = False
    #: it wrote more standard output or error than the harness keeps (run.py OUTPUT_LIMIT) and was ended.
    overflowed: bool = False
    #: the files under its test's working directory came to hold more than the harness allows (run.py FILE_LIMIT), and
    #: it was ended.
    filled: bool = False
    #: it and the processes it started came to hold more memory than the harness allows (run.py MEMORY_LIMIT), and it was
    #: ended.
    outgrew: bool = False
    #: why it could not start, when it could not.
    error: str | None = None
    #: how a compile worker ended before it answered (its exit status), when it did: the compile crashed it (run.py:
    #: NO VERDICT, as a crash of a cold process).
    died: str | None = None

    def text(self) -> str:
        return (self.stdout + b"\n" + self.stderr).decode("utf-8", errors="replace")


@dataclass(frozen=True)
class StepContext:
    """What an operation needs, handed to a hook's `compile(ctx)`, `run(ctx)` or `flag(ctx)`: the test's working
    directory (cwd), the environment, the hang guard, every placeholder's value, the adapter's template for the
    operation filled in (None when the hook replaces a missing one) and the program's standard input: the bytes of the
    file its test declares (`stdin`, §3.1) for the `run` operation of such a test, None everywhere else, where the input
    is closed (end of file). A hook that runs the program feeds `stdin` to it, or the test's declared input is lost."""

    operation: str
    argv: tuple[str, ...] | None
    work: Path
    environment: dict[str, str]
    timeout: float
    placeholders: dict[str, str]
    stdin: bytes | None = None
    #: what the operation is of: the test's id, or `<test id>/<file>` for the compile of another unit of its `compilations`.
    subject: str = ""


def _read_json(path: Path) -> tuple[Any, list[str]]:
    try:
        return json.loads(path.read_text(encoding="utf-8")), []
    except (OSError, ValueError) as e:
        return None, [f"{path.name}: not readable JSON ({e})"]


def _string_map(raw: Any) -> bool:
    return isinstance(raw, dict) and all(isinstance(k, str) and isinstance(v, str) for k, v in raw.items())


def _template(raw: Any) -> bool:
    return isinstance(raw, list) and bool(raw) and all(isinstance(a, str) for a in raw)


def _load_hook(path: Path) -> tuple[ModuleType | None, str | None]:
    spec = importlib.util.spec_from_file_location(f"conformance_hook_{path.stem}", path)
    if spec is None or spec.loader is None:
        return None, f"hook {path.name} is not a Python module"
    module = importlib.util.module_from_spec(spec)
    try:
        spec.loader.exec_module(module)
    except Exception as e:  # noqa: BLE001 — a hook that does not import is a configuration problem, reported as such
        return None, f"hook {path.name} does not import: {e!r}"
    return module, None


def load_adapter(path: Path, editions: Iterable[str] | None = None) -> tuple[Adapter | None, list[str]]:
    """An adapter and its problems; `editions` (the repository's) is checked when given."""
    raw, problems = _read_json(path)
    if raw is None:
        return None, problems
    name = path.name
    if not isinstance(raw, dict):
        return None, [f"{name}: an adapter is a JSON object"]
    problems += [f"{name}: unknown field {k!r}" for k in sorted(set(raw) - ADAPTER_FIELDS)]
    if raw.get("compiler") != path.stem:
        problems.append(f"{name}: compiler is the file's base name {path.stem!r}, not {raw.get('compiler')!r}")
    if not isinstance(raw.get("profile"), str) or not NAME.match(raw.get("profile", "")):
        problems.append(f"{name}: profile names profiles/<compiler>.json")
    eds = raw.get("editions")
    if not _string_map(eds) or not eds:
        problems.append(f"{name}: editions maps each suite edition the adapter runs to the compiler's spelling")
        eds = {}
    if editions is not None:
        known = list(editions)
        problems += [f"{name}: edition {e!r} is not one of {', '.join(known)}" for e in eds if e not in known]
    formats = raw.get("source-formats")
    if (not isinstance(formats, dict) or set(formats) != set(SOURCE_FORMATS)
            or not all(isinstance(v, list) and all(isinstance(a, str) and not PLACEHOLDER.search(a) for a in v) for v in formats.values())
            or formats["fixed"] == formats["free"]):
        problems.append(f"{name}: source-formats maps each of {', '.join(SOURCE_FORMATS)} to the arguments (a list of strings, taken as "
                        f"they are) that ask for it, those of fixed and free not the same")
        formats = {f: [] for f in SOURCE_FORMATS}
    names = raw.get("implementor-names", {})
    if wrong := implementor_names.problems(names):
        problems += [f"{name}: {w}" for w in wrong]
        names = {}
    variables = raw.get("variables", {})
    if not _string_map(variables) or not all(NAME.match(k) for k in variables):
        problems.append(f"{name}: variables maps lower-case names to their defaults")
        variables = {}
    clash = sorted(set(variables) & BUILTIN_PLACEHOLDERS)
    if clash:
        problems.append(f"{name}: variables {', '.join(clash)} are the harness's own placeholders")
    extension = raw.get("source-extension", ".cob")
    if not isinstance(extension, str) or not re.match(r"^\.[A-Za-z0-9]+$", extension):
        problems.append(f"{name}: source-extension is a dot and letters or digits, not {extension!r}")
        extension = ".cob"
    limit = raw.get("name-limit")
    if limit is not None and (not isinstance(limit, int) or isinstance(limit, bool) or limit < 1):
        problems.append(f"{name}: name-limit is a positive integer or absent")
        limit = None
    hook = None
    if "hook" in raw:
        hook_name = raw["hook"]
        hook_path = path.parent / hook_name if isinstance(hook_name, str) else None
        if hook_path is None or hook_path.suffix != ".py" or not hook_path.is_file():
            problems.append(f"{name}: hook names a .py file beside the adapter, not {hook_name!r}")
        else:
            hook, problem = _load_hook(hook_path)
            if problem:
                problems.append(f"{name}: {problem}")
    allowed = BUILTIN_PLACEHOLDERS | frozenset(variables)
    commands: dict[str, tuple[str, ...] | None] = {}
    for op in OPERATIONS:
        template = raw.get(op)
        if template is None and hook is not None and callable(getattr(hook, op, None)):
            commands[op] = None
            continue
        if not _template(template):
            problems.append(f"{name}: {op} is an argv template (a list of strings), or performed by the hook")
            commands[op] = None
            continue
        for arg in template:
            if arg in _OPTIONS and op != "run":
                continue
            for p in PLACEHOLDER.findall(arg):
                if p not in allowed:
                    problems.append(f"{name}: {op} uses {{{p}}}, which is neither a harness placeholder "
                                    f"({', '.join(sorted(BUILTIN_PLACEHOLDERS))}) nor one of its variables")
        commands[op] = tuple(template)
    problems += [f"{name}: {op} has no {FORMAT_OPTIONS} argument, so source-formats would not reach it"
                 for op in COMPILES if commands.get(op) is not None and FORMAT_OPTIONS not in commands[op]]
    options = raw.get("edition-options", {})
    if not isinstance(options, dict) or not all(_template(v) and v for v in options.values()):
        problems.append(f"{name}: edition-options maps an edition to its arguments (a list of strings)")
        options = {}
    problems += [f"{name}: edition-options names the edition {e!r}, which editions does not" for e in options if e not in eds]
    problems += [f"{name}: edition-options uses {{{p}}}: its arguments are taken as they are"
                 for v in options.values() for a in v for p in PLACEHOLDER.findall(a)]
    if options:
        problems += [f"{name}: {op} has no {EDITION_OPTIONS} argument, so edition-options would not reach it"
                     for op in COMPILES if commands.get(op) is not None and EDITION_OPTIONS not in commands[op]]
    repository = _load_repository(name, raw.get("repository"), commands, bool(options), allowed, problems)
    server = _load_compile_server(name, raw.get("compile-server"), commands, allowed, problems)
    diagnostic = re.compile(r"(?!)")
    pattern = raw.get("diagnostic")
    try:
        diagnostic = re.compile(pattern) if isinstance(pattern, str) else diagnostic
        if not isinstance(pattern, str) or "line" not in diagnostic.groupindex:
            problems.append(f"{name}: diagnostic is a regular expression with a `line` group")
    except re.error as e:
        problems.append(f"{name}: diagnostic does not compile: {e}")
    crash = raw.get("crash-exit-codes", [])
    if not isinstance(crash, list) or not all(isinstance(c, int) and not isinstance(c, bool) for c in crash):
        problems.append(f"{name}: crash-exit-codes lists integers")
        crash = []
    reports: dict[str, re.Pattern[str] | None] = {"crash-report": None, "compiler-remark": None}
    for member in [m for m in reports if m in raw]:
        try:
            pattern = re.compile(raw[member]) if isinstance(raw[member], str) else None
        except re.error as e:
            problems.append(f"{name}: {member} does not compile: {e}")
            continue
        if pattern is None or pattern.search(""):
            problems.append(f"{name}: {member} is a regular expression that matches the lines it names, never an empty one")
            continue
        reports[member] = pattern
    termination = raw.get("termination", {})
    if "termination" in raw:
        listed = list(termination.values()) if isinstance(termination, dict) and set(termination) == set(TERMINATIONS) else []
        codes = [c for statuses in listed if isinstance(statuses, list) for c in statuses]
        if (not listed or not all(isinstance(statuses, list) and statuses for statuses in listed)
                or not all(isinstance(c, int) and not isinstance(c, bool) for c in codes)):
            problems.append(f"{name}: termination maps {' and '.join(TERMINATIONS)} each to the exit statuses that indicate it (integers)")
            termination = {}
        elif len(set(codes)) != len(codes) or set(codes) & set(crash):
            problems.append(f"{name}: an exit status indicates one termination, and none of crash-exit-codes indicates any")
            termination = {}
    environment = raw.get("environment", {})
    if not _string_map(environment):
        problems.append(f"{name}: environment maps variable names to templates")
        environment = {}
    locales = raw.get("default-locales")
    if locales is not None and (not isinstance(locales, dict) or set(locales) != set(DEFAULT_LOCALES)
                                or not all(_string_map(v) and v and all(PLACEHOLDER.findall(t) == ["locale"] for t in v.values())
                                           for v in locales.values())
                                or locales["user"] == locales["system"]):
        problems.append(f"{name}: default-locales maps each of {' and '.join(DEFAULT_LOCALES)} to its own environment, variable names to "
                        f"templates over {{locale}}")
        locales = None
    assign = raw.get("assign", {})
    assign_env: dict[str, str] = {}
    if not isinstance(assign, dict) or set(assign) - {"environment"} or not _string_map(assign.get("environment", {})):
        problems.append(f"{name}: assign is absent (an ASSIGN name is a file of the working directory) or "
                        f"{{\"environment\": {{VARIABLE: VALUE}}}} over {{name}} and {{path}}")
    else:
        assign_env = dict(assign.get("environment", {}))
        for template in (*assign_env, *assign_env.values()):
            for p in PLACEHOLDER.findall(template):
                if p not in ASSIGN_PLACEHOLDERS:
                    problems.append(f"{name}: assign uses {{{p}}}; its placeholders are {{name}} and {{path}}")
    if problems:
        return None, problems
    return Adapter(compiler=raw["compiler"], profile=raw["profile"], editions=dict(eds), source_formats={k: tuple(v) for k, v in formats.items()},
                   implementor_names=dict(names), variables=dict(variables), source_extension=extension, name_limit=limit, commands=commands,
                   diagnostic=diagnostic, crash_exit_codes=frozenset(crash),
                   crash_report=reports["crash-report"], compiler_remark=reports["compiler-remark"], environment=dict(environment),
                   assign_environment=assign_env, hook=hook, path=path, compile_server=server, repository=repository, default_locales=locales,
                   edition_options={e: tuple(v) for e, v in options.items()},
                   termination={how: frozenset(statuses) for how, statuses in termination.items()}), []


def _load_repository(name: str, raw: Any, commands: dict[str, tuple[str, ...] | None], edition_options: bool, allowed: frozenset[str],
                     problems: list[str]) -> Repository | None:
    """The adapter's `repository`, or None when it names none; each problem is appended to `problems`."""
    reach = [op for op in COMPILES if REPOSITORY_OPTIONS in (commands.get(op) or ())]
    if raw is None:
        problems += [f"{name}: {op} has {REPOSITORY_OPTIONS} and the adapter no repository" for op in reach]
        return None
    states = {m: raw.get(m) for m in REPOSITORY_MECHANISMS} if isinstance(raw, dict) else {}
    lists = [a for s in states.values() if isinstance(s, dict) for a in s.values()]
    if (not isinstance(raw, dict) or set(raw) != {"compile", *REPOSITORY_MECHANISMS} or not _template(raw["compile"])
            or not all(isinstance(s, dict) and set(s) == {"on", "off"} for s in states.values())
            or not all(isinstance(a, list) and all(isinstance(x, str) for x in a) for a in lists)):
        problems.append(f"{name}: repository is {{\"compile\": [argv template], \"update\": {{\"on\": [arguments], \"off\": [...]}}, "
                        f"\"check\": {{\"on\": [...], \"off\": [...]}}}}")
        return None
    problems += [f"{name}: repository asks for {m} on and off with the same arguments" for m, s in states.items() if s["on"] == s["off"]]
    problems += [f"{name}: {what} has no {REPOSITORY_OPTIONS} argument, so repository would not reach it"
                 for what, has in (*((op, op in reach) for op in COMPILES if commands.get(op) is not None),
                                   ("repository's compile", REPOSITORY_OPTIONS in raw["compile"])) if not has]
    if FORMAT_OPTIONS not in raw["compile"]:
        problems.append(f"{name}: repository's compile has no {FORMAT_OPTIONS} argument, so source-formats would not reach it")
    if edition_options and EDITION_OPTIONS not in raw["compile"]:
        problems.append(f"{name}: repository's compile has no {EDITION_OPTIONS} argument, so edition-options would not reach it")
    for p in (p for a in (*raw["compile"], *(x for one in lists for x in one)) if a not in _OPTIONS
              for p in PLACEHOLDER.findall(a)):
        if p not in allowed:
            problems.append(f"{name}: repository uses {{{p}}}, which is neither a harness placeholder nor one of its variables")
    return Repository(tuple(raw["compile"]), {m: {on == "on": tuple(a) for on, a in s.items()} for m, s in states.items()})


def _load_compile_server(name: str, raw: Any, commands: dict[str, tuple[str, ...] | None], allowed: frozenset[str],
                         problems: list[str]) -> CompileServer | None:
    """The adapter's `compile-server`, or None when it names none; each problem is appended to `problems`."""
    if raw is None:
        return None
    command, operations = (raw.get("command"), raw.get("operations")) if isinstance(raw, dict) else (None, None)
    if (not isinstance(raw, dict) or set(raw) - {"command", "operations"} or not _template(command) or not command
            or not isinstance(operations, list) or not operations or len(set(operations)) != len(operations)
            or not all(op in COMPILES for op in operations)):
        problems.append(f"{name}: compile-server is {{\"command\": [argv template], \"operations\": [any of {', '.join(COMPILES)}]}}")
        return None
    for arg in command:
        for p in PLACEHOLDER.findall(arg):
            if p not in allowed:
                problems.append(f"{name}: compile-server uses {{{p}}}, which is neither a harness placeholder nor one of its variables")
    for op in operations:
        template = commands.get(op)
        if template is None or template[0] != command[0]:
            problems.append(f"{name}: compile-server serves {op}, whose command must start with the server's own "
                            f"{command[0]!r} (the worker is that compiler, warm)")
    return CompileServer(tuple(command), tuple(operations))


def load_profile(path: Path, editions: Iterable[str] | None = None, requirable: frozenset[str] | None = None,
                 implementor_defined: dict[int, tuple[str, ...]] | None = None) -> tuple[Profile | None, list[str]]:
    """A profile and its problems. What only the repository knows (its editions, the annexes' names and the optional
    construct rows, the A.1 items whose values the standard enumerates) is checked when given: by the generator's
    audit, never by a run."""
    raw, problems = _read_json(path)
    if raw is None:
        return None, problems
    name = path.name
    if not isinstance(raw, dict):
        return None, [f"{name}: a profile is a JSON object"]
    problems += [f"{name}: unknown field {k!r}" for k in sorted(set(raw) - PROFILE_FIELDS)]
    if raw.get("compiler") != path.stem:
        problems.append(f"{name}: compiler is the file's base name {path.stem!r}, not {raw.get('compiler')!r}")
    eds = raw.get("editions")
    if not isinstance(eds, list) or not all(isinstance(e, str) for e in eds) or len(set(eds)) != len(eds or []):
        problems.append(f"{name}: editions lists the editions the compiler supports, each once")
        eds = []
    if editions is not None:
        known = list(editions)
        problems += [f"{name}: edition {e!r} is not one of {', '.join(known)}" for e in eds if e not in known]
        if [e for e in known if e in eds] != eds:
            problems.append(f"{name}: editions are listed in ascending order")
    claims: dict[str, dict[str, str]] = {}
    for key, prefixes, names in (("modules", ("A.4.",), "A.4.<n>"), ("elements", ("A.3-", "A.1-"), "A.3-<n> or A.1-<n>")):
        value = raw.get(key, {})
        if not _string_map(value):
            problems.append(f"{name}: {key} maps each claimed name to the evidence for the claim")
            value = {}
        for claim, why in value.items():
            if not ANNEX_NAME.match(claim) or not claim.startswith(prefixes):
                problems.append(f"{name}: {key} names {names}, not {claim!r}")
            elif requirable is not None and claim not in requirable:
                problems.append(f"{name}: {claim} is not an {'Annex A.4 module' if key == 'modules' else 'Annex A.3 element'} "
                                f"of the standard" + (", nor a form requires.ASSUMED names" if key == "elements" else ""))
            if not why.strip():
                problems.append(f"{name}: the claim {claim} states its evidence")
        claims[key] = dict(value)
    constructs = raw.get("constructs", {})
    if not _string_map(constructs):
        problems.append(f"{name}: constructs maps each claimed construct row to the evidence for the claim")
        constructs = {}
    for claim, why in constructs.items():
        if not NAME.match(claim):
            problems.append(f"{name}: constructs names a construct row's id, not {claim!r}")
        elif requirable is not None and claim not in requirable:
            problems.append(f"{name}: {claim} is no construct row that records the editions where its element is "
                            f"optional (`optionalIn`)")
        if not why.strip():
            problems.append(f"{name}: the claim {claim} states its evidence")
    versions = raw.get("versions", {})
    if not isinstance(versions, dict) or not all(re.match(r"\A\d+\.\d+\Z", v) and _string_map(c) for v, c in versions.items()):
        problems.append(f"{name}: versions maps a release line (`3.3`) to the names it provides beyond the other claims and their evidence")
        versions = {}
    for line, more in versions.items():
        for claim, why in more.items():
            if not ANNEX_NAME.match(claim) or requirable is not None and claim not in requirable:
                problems.append(f"{name}: versions {line} names an Annex A.4 module, an A.3 element or an assumed form (requires.ASSUMED), not {claim!r}")
            if claim in claims["modules"] or claim in claims["elements"]:
                problems.append(f"{name}: versions {line} claims {claim}, which the profile claims of every version")
            if not why.strip():
                problems.append(f"{name}: the claim {claim} of {line} states its evidence")
    withdrawn = raw.get("versions-without", {})
    if not isinstance(withdrawn, dict) or not all(re.match(r"\A\d+\.\d+\Z", v) and _string_map(c) for v, c in withdrawn.items()):
        problems.append(f"{name}: versions-without maps a release line (`4.0`) to the claims a build of it does not meet and their evidence")
        withdrawn = {}
    for line, less in withdrawn.items():
        for claim, why in less.items():
            if claim not in claims["modules"] and claim not in claims["elements"]:
                problems.append(f"{name}: versions-without {line} names {claim}, which modules and elements do not claim")
            if not why.strip():
                problems.append(f"{name}: versions-without {line} states no evidence for {claim}")
    values: dict[int, str] = {}
    a1 = raw.get("implementor-defined", {})
    if not _string_map(a1) or not all(k.isdigit() for k in a1):
        problems.append(f"{name}: implementor-defined maps Annex A.1 item numbers to the compiler's value")
        a1 = {}
    values = {int(k): v for k, v in a1.items()}
    if implementor_defined is not None:
        for item, allowed in sorted(implementor_defined.items()):
            if item not in values:
                problems.append(f"{name}: states no value of Annex A.1 item {item} (one of {', '.join(allowed)})")
            elif values[item] not in allowed:
                problems.append(f"{name}: item {item} is {values[item]!r}; the standard enumerates "
                                f"{', '.join(allowed)}")
        problems += [f"{name}: item {i} is not an A.1 item whose values implementor-defined.json enumerates"
                     for i in sorted(set(values) - set(implementor_defined))]
    words = raw.get("extra-reserved-words", {})
    extra: dict[str, frozenset[str]] = {}
    if not isinstance(words, dict):
        problems.append(f"{name}: extra-reserved-words maps an edition to its list of words")
        words = {}
    for edition, listed in words.items():
        if edition not in eds:
            problems.append(f"{name}: extra-reserved-words names {edition!r}, which the profile does not support")
        if not isinstance(listed, list) or not all(isinstance(w, str) and WORD.match(w) for w in listed):
            problems.append(f"{name}: extra-reserved-words {edition} lists upper-case COBOL words")
            continue
        extra[edition] = frozenset(listed)
    if problems:
        return None, problems
    return Profile(compiler=raw["compiler"], editions=tuple(eds), modules=claims["modules"],
                   elements=claims["elements"], constructs=dict(constructs), implementor_defined=values, extra_reserved_words=extra,
                   path=path, versions={line: dict(more) for line, more in versions.items()},
                   withdrawn={line: dict(less) for line, less in withdrawn.items()}), []


# ── one file per test ────────────────────────────────────────────────────────────────────────────────────────────────

def sidecar_key(file_name: str) -> str:
    """The key a one-file-per-test registry file stands for: `<id>.json` is `<id>`, and `<id>.<step file>.json` is
    `<id>/<step file>` (a build step of a multi-unit test, §3.1). A test id holds no `.` (§3.1 `id`), so the first one
    begins the step file."""
    test_id, _, step = file_name.removesuffix(".json").partition(".")
    return f"{test_id}/{step}" if step else test_id


def sidecar_name(key: str) -> str:
    """The name of the file that holds `key`'s entry: the inverse of `sidecar_key`."""
    return key.replace("/", ".") + ".json"


def load_sidecars(directory: Path, root: Path) -> tuple[dict[str, Any], list[tuple[str, str]]]:
    """A one-file-per-test registry (§4): key -> the entry its file holds, and the problems of the directory, each `(its
    path relative to root, what is wrong)`: a file that is not `<key>.json`, a subdirectory, a file that is not JSON. An
    absent directory holds no entry. The one listing gives each name its kind (`os.scandir`), so a file costs its read
    alone, not a stat beside it."""
    entries: dict[str, Any] = {}
    problems: list[tuple[str, str]] = []
    try:
        with os.scandir(directory) as listing:
            found = sorted(listing, key=lambda entry: entry.name)
    except (FileNotFoundError, NotADirectoryError):
        return entries, problems
    for entry in found:
        if not entry.is_file() or not entry.name.endswith(".json") or entry.name.startswith("."):
            problems.append(((directory / entry.name).relative_to(root).as_posix(),
                             "a registry directory holds one `<test id>.json` per test and nothing else"))
            continue
        try:
            with open(entry.path, encoding="utf-8") as f:
                entries[sidecar_key(entry.name)] = json.load(f)
        except ValueError as e:
            problems.append(((directory / entry.name).relative_to(root).as_posix(), f"is not JSON: {e}"))
    return entries, problems


def write_sidecars(directory: Path, entries: dict[str, Any]) -> None:
    """Make `directory` the one-file-per-test registry of exactly `entries`: each entry's JSON on one line in its own file
    (`sidecar_name`), written only when the file does not already hold that entry (a file spelled otherwise that holds it
    is left as it is), the `.json` file of a key `entries` lacks deleted, and the directory removed when it is left empty."""
    by_name = {sidecar_name(key): entry for key, entry in entries.items()}
    directory.mkdir(parents=True, exist_ok=True)
    for f in list(directory.iterdir()):
        if f.suffix == ".json" and f.name not in by_name:
            f.unlink()
    for name, entry in by_name.items():
        write_entry(directory / name, entry)
    if not any(directory.iterdir()):
        directory.rmdir()


def write_entry(path: Path, entry: Any) -> None:
    """Write `entry` to `path` as JSON on one line, unless the file already holds it."""
    try:
        if json.loads(path.read_text(encoding="utf-8")) == entry:
            return
    except (FileNotFoundError, ValueError):
        pass
    path.write_text(json.dumps(entry, ensure_ascii=False) + NL, encoding="utf-8", newline=NL)


def load_editions(directory: Path, root: Path,
                  header: str = "") -> tuple[dict[str, dict[str, Any]] | None, list[tuple[str, str]]]:
    """A record of one file per test at each edition, `<directory>/<edition>/<test id>.json` (§4): `{edition: {test id:
    entry}}`, and its problems, each `(its path relative to root, what is wrong)`: anything in `directory` but an
    edition's directory (and the record's `header` file, which the record's own reader reads), and each edition's
    `load_sidecars` problems. An absent directory is no record (None)."""
    try:
        with os.scandir(directory) as listing:
            found = sorted(listing, key=lambda entry: entry.name)
    except FileNotFoundError:
        return None, []
    except NotADirectoryError:
        return None, [(directory.relative_to(root).as_posix(), "a file where a record of one file per test belongs, "
                       "`<edition>/<test id>.json` under a directory of this name")]
    editions: dict[str, dict[str, Any]] = {}
    problems: list[tuple[str, str]] = []
    for entry in found:
        if entry.name == header:
            continue
        if not entry.is_dir():
            problems.append(((directory / entry.name).relative_to(root).as_posix(), "a record holds one directory per "
                             "edition, each holding one `<test id>.json` per test, and nothing else"))
            continue
        editions[entry.name], bad = load_sidecars(directory / entry.name, root)
        problems += bad
    return editions, problems


def write_editions(directory: Path, editions: dict[str, dict[str, Any]], header: str = "") -> None:
    """Make `directory` the record of exactly `editions` (`{edition: {test id: entry}}`, `load_editions`), each edition's
    directory through `write_sidecars`: an edition `editions` lacks is removed with its files, the record's `header` file
    is the record's own writer's and kept, and the directory is removed when it is left empty."""
    directory.mkdir(parents=True, exist_ok=True)
    for d in list(directory.iterdir()):
        if d.name != header and d.name not in editions:
            write_sidecars(d, {})
    for edition, entries in editions.items():
        write_sidecars(directory / edition, entries)
    if not any(directory.iterdir()):
        directory.rmdir()


# ── the baselines ────────────────────────────────────────────────────────────────────────────────────────────────────

def baseline_dir(root: Path, compiler: str) -> Path:
    """The directory of `compiler`'s baseline under the suite `root`."""
    return root / BASELINES / compiler


def _baseline(root: Path, compiler: str) -> tuple[dict[str, dict[str, str]] | None, list[tuple[str, str]]]:
    """`compiler`'s baseline as `{edition: {test id: verdict}}`, and its problems, each `(its path relative to root, what
    is wrong)`; a missing directory is no baseline (None) and no problem."""
    record, problems = load_editions(baseline_dir(root, compiler), root)
    if record is None:
        return None, problems
    verdicts: dict[str, dict[str, str]] = {}
    for edition, entries in record.items():
        verdicts[edition] = {}
        for test, entry in entries.items():
            where = f"{BASELINES}/{compiler}/{edition}/{sidecar_name(test)}"
            if not isinstance(entry, dict) or set(entry) != {"verdict"}:
                problems.append((where, 'a baseline entry is {"verdict": <verdict>}'))
            elif entry["verdict"] not in VERDICTS:
                problems.append((where, f"{entry['verdict']!r} is not one of {', '.join(VERDICTS)}"))
            else:
                verdicts[edition][test] = entry["verdict"]
    return (None if problems else verdicts), problems


def load_baseline(root: Path, compiler: str) -> tuple[dict[str, dict[str, str]] | None, list[str]]:
    """`{edition: {test id: verdict}}` and its problems, each naming its file under the suite `root`; a missing baseline is
    no baseline (None) and no problem."""
    verdicts, problems = _baseline(root, compiler)
    return verdicts, [f"{where}: {why}" for where, why in problems]


def write_baseline(root: Path, compiler: str, verdicts: dict[str, dict[str, str]]) -> None:
    """Make `compiler`'s baseline hold exactly `verdicts` (`{edition: {test id: verdict}}`), one file per test and edition."""
    write_editions(baseline_dir(root, compiler),
                   {e: {t: {"verdict": v} for t, v in tests.items()} for e, tests in verdicts.items()})


#: Every baseline under a suite, by the name `baselines/` holds it under: `_baseline`'s pair (`load_baselines`).
Baselines = dict[str, tuple[dict[str, dict[str, str]] | None, list[tuple[str, str]]]]


def load_baselines(root: Path) -> Baselines:
    """Every baseline under the suite `root`, read once for every check of them: one directory per compiler with a
    baseline, and anything else `baselines/` holds, which `_baseline` refuses."""
    try:
        names = sorted(p.name for p in (root / BASELINES).iterdir())
    except FileNotFoundError:
        return {}
    return {name: _baseline(root, name) for name in names}


def stale_records(recorded: Baselines, suites: dict[str, set[str]]) -> list[tuple[str, str]]:
    """Every baseline entry (`load_baselines`) naming a test its edition's suite does not hold (a test withdrawn or
    renamed), as `(relative path, message)`. Such an entry says nothing wrong about the tests: only the record is out of
    date, and `run.py --record-baseline` is what brings it up to date, so the generator reports it without refusing to
    write the suites that run needs."""
    out: list[tuple[str, str]] = []
    for compiler, (verdicts, _) in recorded.items():
        for edition, tests in (verdicts or {}).items():
            if edition in suites:
                out += [(f"{BASELINES}/{compiler}/{edition}/{sidecar_name(t)}",
                         f"{edition} {t}: no test of the {edition} suite has this id")
                        for t in sorted(set(tests) - suites[edition])]
    return out


def check_tree(root: Path, editions: list[str], requirable: frozenset[str],
               implementor_defined: dict[int, tuple[str, ...]],
               suites: dict[str, set[str]], recorded: Baselines) -> list[tuple[str, str]]:
    """Every problem of every adapter and profile under `root` and every baseline of `recorded` (`load_baselines`), as
    `(relative path, message)`: the shape of each, an adapter naming no profile or mapping an edition its profile
    supports to nothing, a baseline of no adapter or of an edition that is no suite, and anything `baselines/` holds that
    is no compiler's directory (a baseline naming a test its edition's suite does not hold is `stale_records`, not a
    problem of the tree: the recorder removes it). `suites`: edition -> its test ids."""
    out: list[tuple[str, str]] = []
    profiles: dict[str, Profile] = {}
    for path in sorted((root / "profiles").glob("*.json")):
        profile, problems = load_profile(path, editions, requirable, implementor_defined)
        out += [(f"profiles/{path.name}", p) for p in problems]
        if profile is not None:
            profiles[path.stem] = profile
    adapters: set[str] = set()
    for path in sorted((root / "adapters").glob("*.json")):
        adapter, problems = load_adapter(path, editions)
        out += [(f"adapters/{path.name}", p) for p in problems]
        if adapter is None:
            continue
        adapters.add(adapter.compiler)
        profile = profiles.get(adapter.profile)
        if profile is None:
            if not (root / "profiles" / f"{adapter.profile}.json").is_file():
                out.append((f"adapters/{path.name}", f"profile {adapter.profile!r} has no profiles/{adapter.profile}.json"))
            continue
        for e in profile.editions:
            if e not in adapter.editions:
                out.append((f"adapters/{path.name}", f"its profile supports {e}, which editions does not map"))
        if profile.claims(TERMINATION_ELEMENT) != bool(adapter.termination):
            out.append((f"adapters/{path.name}", f"termination, the exit statuses that indicate how a run unit ended, is stated where "
                                                 f"the profile claims {TERMINATION_ELEMENT}, and nowhere else"))
    # The loaders name the file in each problem (a run reports them alone); here the path already does.
    out = [(rel, message.removeprefix(f"{Path(rel).name}: ")) for rel, message in out]
    for name, (verdicts, problems) in recorded.items():
        rel = f"{BASELINES}/{name}"
        out += problems
        if any(where == rel for where, _ in problems):
            continue                        # no record at all: a file where a compiler's directory belongs
        if name not in adapters:
            out.append((rel, f"a baseline of {name!r}, which has no adapter"))
        out += [(f"{rel}/{edition}", f"edition {edition!r} is no suite") for edition in (verdicts or {})
                if edition not in suites]
    return out
