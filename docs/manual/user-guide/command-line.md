---
title: The cobol command
description: The cobol command line, its options, the files it writes, what it prints and the exit statuses it returns.
sidebar:
  order: 1
---

```text
cobol <source> [options]
cobol --explain <code>
cobol check-batch <manifest>
cobol points-batch <manifest> --frames <rules> --operands <rules> [--flat <rules>]
cobol serve
cobol mcs status [--mcs <directory>]
cobol mcs reset [--mcs <directory>]
```

`cobol` compiles one COBOL compilation group, the source file named by `<source>`, to a .NET assembly. The default
output is the source path with the extension `.dll`. Every value option accepts both the form `--output out.dll` and
the form `--output=out.dll`.

## Options

| Option | Effect |
|---|---|
| `-o`, `--output <out.dll>` | the output assembly path |
| `--run` | runs the program after a successful compile and returns its exit status |
| `--std <85\|2002\|2014\|2023>` | the ISO edition to compile for (default 2023, or 85 with `--nist`); see [Editions](../editions/) |
| `--permissive` | accepts a construct the chosen edition removed, with a warning in place of the error; see [Editions](../editions/) |
| `--flag-extensions` | warns (COBOL2894) at every use of a nonstandard extension the compiler accepts; see [Editions](../editions/) |
| `--suppress <NAME>` | does not report a warning (repeatable): `NAME` is a diagnostic code (`COBOL2187`), a diagnostic id or a suppress key (`recognized-not-implemented`); an error is never suppressed, and a name no diagnostic has is refused |
| `--conformance-checking <on\|off>` | whether the compilation checks the conformance rules for parameters, returning items and interfaces (ISO 4.2.2; 14.8.2, 14.8.3, 9.3.8.2.3), each violation a compile-time error (default `on`); `off` asks none of them, so the program compiles and the standard defines no result for a nonconforming activation; an INVOKE still locates its method when it runs, so an argument that does not match the method's parameter raises EC-OO-METHOD, and the compiler warns of it |
| `--timings` | prints a per-phase timing table to standard error after the compile: wall time, JIT time and JIT-compiled method count for preprocess, lex/parse, bind, validate, lower, print C#, Roslyn compile, Roslyn emit, write and listing, then each bind pass's time, then a `back end:` line naming the back end that produced the assembly and, when `auto` chose it, why it was not the IL writer |
| `--source-format <fixed\|free\|auto>` | the reference format the source starts in (default `fixed`); see [Source format and COPY libraries](../source-format/) |
| `--copy <DIR>` | a directory searched for COPY library text; repeat the option for several |
| `--sign-encoding <ibm\|ascii>` | how DISPLAY stores the sign of a signed item whose sign is not SEPARATE (default `ibm`) |
| `--numeric-display <decimal\|digits>` | how DISPLAY shows, and ACCEPT reads, a numeric item (default `decimal`) |
| `--backend <auto\|csharp\|srm\|cecil>` | the back end that generates the assembly (default `auto`, which is `csharp` today; the variable `WISEOWL_COBOL_BACKEND` sets the default when the option is absent): `csharp` writes C# and compiles it with Roslyn, `srm` and `cecil` write the .NET intermediate language directly, with System.Reflection.Metadata and with Mono.Cecil, and write no `.g.cs`. They refuse by name a program that uses a construct they do not compile yet (diagnostic `CIL0001`, exit status 69); see [Choosing a back end](#choosing-a-back-end) |
| `--emit-csharp` | writes the generated C#, `<out>.g.cs`, beside the assembly. `auto` and `csharp` write it with or without the option; with `srm` and `cecil` the option is a usage error |
| `--repository-update <on\|off>` | whether the assembly carries the signatures other compilations bind against (default `on`) |
| `--repository <DIR>` | a directory of compiled assemblies searched for a program or function the REPOSITORY paragraph names and the compilation group does not define (repeatable; default: the output directory) — see [Separately compiled units](../../separately-compiled-units/) |
| `--reference <FILE.dll>` | a compiled assembly searched after the `--repository` directories (repeatable) |
| `--repository-check <on\|off>` | whether a unit whose signature differs from the repository's information is flagged with a warning (default `on`) |
| `--repository-definitions <on\|off>` | whether each published class that is not FINAL carries its definition (its source text after COPY and REPLACE), so that a later compilation can inherit it beside another imported class (default `off`); a class with a compiler directive written inside it is published without it, with warning COBOL9437 |
| `--listing [on\|off]` | writes the source listing `<out>.lst` (a bare `--listing` is `on`); default `on` at `--std 85`, `off` at the later editions — see [The source listing](../listing/) |
| `--listing-output <BASE>` | writes the listing to `BASE.lst` (and `BASE.lst.json` with `--listing-format json`, `BASE.lst.html` with `--listing-format html`), or with `-` to standard output in the one format requested (implies a listing) |
| `--listing-format text\|json\|html` | a listing format to write, repeatable: `text` (`BASE.lst`, the default), `json` (`BASE.lst.json`, the versioned JSON listing with its published schema) or `html` (`BASE.lst.html`, the hyperlinked page; implies a listing) — see [The source listing](../listing/) |
| `--listing-sections <LIST>` | the listing's sections, a comma list of `source`, `programs`, `diagnostics`, `options`, `statistics`, `data-map`, `xref`, `object-map`, `object-code`, `standard` and `all` (default `standard`, every section but `data-map`, `xref`, `object-map` and `object-code`; implies a listing) — see [The source listing](../listing/) |
| `--listing-page-length <N>` | listing lines per page, the heading included (default 60; `0` paginates only at page-eject lines and new programs) |
| `--listing-page-width <N>` | listing columns per page, 100 to 255 (default 132) |
| `--nist [NAME]` | the placeholder preprocessing the NIST CCVS test programs need; for running that suite, not for application code. `NAME` is the test's name (default: the source file's name without its extension). The option makes 85 the default edition, so a listing is written by default too |
| `--version` | prints the compiler's version |
| `-?`, `-h`, `--help` | prints the options |

### Choosing a back end

`--backend` selects how the assembly is generated; every back end writes the same kind of assembly, runs on the same
runtime library and produces the same output for a program it compiles.

| `--backend` | How the assembly is made |
|---|---|
| `auto` (default) | the compiler picks per program: while no construct family is lowered to IL it is exactly `csharp`; later it writes IL for a program every construct of which the IL emitter owns, else C#. Which IL writer `auto` uses is decided by measurement; today it is Cecil. The `--timings` line and the `--backend` row of the listing's options section name the back end it chose and, when that is not the IL writer, why (this is never an error) |
| `csharp` | the compiler writes C# (`hello.g.cs`) and Roslyn compiles it; it compiles every program |
| `srm` | the compiler writes the intermediate language directly with System.Reflection.Metadata; no C# and no `.g.cs` |
| `cecil` | the same with Mono.Cecil |

`srm` and `cecil` compile the constructs they have been built for. A program that uses any other construct is refused:
no file is written, each construct is reported once as `CIL0001`, naming the back end and the construct, and the exit
status is 69. Nothing is compiled another way; recompile with `--backend csharp`. A value other than the four names is
a usage error that lists them.

### The representation options

`--sign-encoding` and `--numeric-display` choose between two representations the standard leaves to the implementor
(ISO/IEC 1989:2023 section 13.18.52.4 general rules 4 and 5, and section 14.9.11.4 general rule 1; Annex A.1 items 177,
178 and 56). They apply to every edition alike.

With a signed `PIC S9(3)` item holding -123 redefined as `PIC X(3)`, the option decides which character DISPLAY shows
for the last digit:

| `--sign-encoding` | The characters shown |
|---|---|
| `ibm` (default) | `12L`, the IBM and Micro Focus overpunch: `{` and `A` to `I` for positive digits, `}` and `J` to `R` for negative |
| `ascii` | `12s`, plain digits for positive values and `p` to `y` for negative |

Compile every program, function and class of an application with the same `--sign-encoding`. They share storage: an argument
passed by reference, an `EXTERNAL` item and a group all carry the stored characters. When two modules that each hold a
signed item without `SIGN IS SEPARATE` (usage `DISPLAY` or `NATIONAL`) were compiled with different values, WiseOwl COBOL
does not run them together: the compiler refuses the `REPOSITORY` entry that names the other module
([COBOL9742](../../reference/diagnostics/cobol9742/)), and a `CALL` of its program takes the `ON EXCEPTION` phrase or ends the run
with a message that names both options. A module whose signs are all `SEPARATE`, binary or packed runs with either.

A data file does not record the convention its records were written with. Read a file with programs compiled as the ones
that wrote it, or describe the signed items of a file you exchange with `SIGN IS TRAILING SEPARATE`.

`--numeric-display decimal` (the default) shows a numeric item with its decimal point and a leading sign, so
`PIC S9(5)V99 COMP-3` holding -12.5 displays as `-00012.50`. `--numeric-display digits` shows the digit image
instead.

## Output files

For `cobol hello.cob -o out/hello.dll` the files `hello.dll`, `hello.pdb` (its debugging symbols: one sequence point per COBOL
statement, at the line and column it is written, so a .NET debugger steps through the COBOL source), `hello.runtimeconfig.json`,
`WiseOwl.Cobol.Runtime.dll` and `hello.g.cs` are written to `out/`, and with a listing (the default at `--std 85`) `hello.lst` too. A compilation group with no main program (for instance, one that holds only
subprograms or a function) is a library: it writes no `.runtimeconfig.json`, `--run` does not apply to it (exit status
64), and a .NET host calls its programs; see
[.NET interoperability](../../dotnet-interop/).

## What the compiler prints

Diagnostics go to the standard error stream, one per line, in the form `file(line,column): severity CODE: message
(address)`, where the address is the code's page in the diagnostics reference
(`https://www.wiseowlsoftware.com/cobol/docs/next/reference/diagnostics/cobol1639/` for `COBOL1639`). A line from the C#
compiler or the IL writer (`CS0103`, `CIL0001`) has no page and no address.
Warnings print whether or not the compile succeeds, so a migration warning is visible on a build that passes. A
`>>DISPLAY` compiler directive writes its text to the stream it names (ISO section 7.3.12.4, Annex A.1 item 53).

## Exit status

| Status | Meaning |
|---|---|
| 0 | the compile succeeded (with `--run`: the program ended normally) |
| 1 | a usage error: the command does not have the option, the option does not take the value, two options do not go together, or the source is missing or written twice. The command prints what is wrong and the options, and compiles nothing |
| 64 | `--run` was given for a library, which has no main program to run; or `--explain` was given a code that has no page; or a `serve` worker refused the request |
| 65 | the source is wrong: a parse error or a conformance or binding diagnostic |
| 66 | the source file was not found; or `cobol mcs` was given a directory that does not exist |
| 69 | the selected back end does not compile a construct the program uses yet (`--backend srm` or `--backend cecil`; diagnostic `CIL0001`, which names the construct): the source is correct, and `--backend csharp` compiles it |
| 70 | an internal error, a fault of the compiler and not of the source: the C# the compiler generated was refused by Roslyn, or a compiler pass threw an exception (the output begins `internal compiler error:`, names the pass and prints the exception with its stack) |
| 72 | the compiler's own files are not whole: its runtime library or a reference assembly is missing or damaged. The message names the file; install the compiler again |
| 73 | the output cannot be written: the path names no file in a directory (a device such as `NUL`, which `/dev/null` becomes in a Windows POSIX shell, or a volume root), or the file system refuses a file the compile writes |
| 74 | `cobol mcs`: the store `mcs.store` cannot be read or written, or its file system cannot lock it |
| 75 | `cobol mcs reset`: a program has the message control system open, so nothing was changed; try again when it has ended |

With `--run` the status is the program's own: the value of the `STATUS n` of a `STOP RUN` (or of a main program's
`GOBACK` in COBOL 2023), whether `WITH ERROR` or `WITH NORMAL` precedes it; 1 for `WITH ERROR` with no status and for
an abnormal termination; 0 otherwise. A `.NET` host that starts the program itself receives the same information.
[Run units and STOP RUN](../run-units/) has the full mapping.

The variables that set a default for the command or change a compiled program's run are in
[Environment variables](../environment-variables/).

## --explain

`cobol --explain <code>` prints the page of a diagnostic code from the diagnostics reference, as plain text, followed by
the page's address, and exits 0. The code is read without regard to case, and a bare number is a `COBOL` code:
`cobol --explain 1639` prints the page of `COBOL1639`. The page is the one the compiler was built with, so it describes
the diagnostic this compiler reports. A code that has no page prints a message naming it and exits 64.

## mcs

`cobol mcs status` prints what the message control system of the [communication facility](../communication/) holds: whether
the store was seeded from the `mcs.json` that is there now, every queue, source, destination and terminal with its state and
its messages, the length of every device's output, and every `RECEIVE` that waits. It waits for a statement of a running
program to end, and changes nothing.

`cobol mcs reset` empties the store, so that the next program starts from `mcs.json` again, and deletes the sockets that
programs which were killed left behind. It is refused, with status 75, while a program has the message control system open. The
`.out` files are kept: the next message to a device follows what its file holds.

Both use the directory `--mcs` names, else the one the variable `WISEOWL_COBOL_MCS` names, else the current directory. They serve
the communication facility of COBOL 1985 and 2002; the servers of COBOL 2023's `SEND` and `RECEIVE` keep no store.

## check-batch

`cobol check-batch <manifest>` parses, edition-checks and binds many sources in one process without emitting
code, which is how the compiler's own test suites sweep thousands of programs. The manifest is a tab-separated file;
each line is `source<TAB>std<TAB>nist-name<TAB>permissive`, with `permissive` 0 or 1 and the last three fields
optional. The command prints `source<TAB>std<TAB>PASS` or `FAIL` for each line and exits 0.

## points-batch

`cobol points-batch <manifest> --frames <rules> --operands <rules> [--flat <rules>]` parses many sources in one process
and prints what the parse holds, which is how the conformance suite measures which general-format alternatives its
tests write. Each manifest line is `source<TAB>std<TAB>source-format`. For each line the command prints one JSON line,
`{"source", "std", "parsed", "nodes"}`, in the manifest's order: `nodes` lists every parse node of the grammar rules
`--frames` names, each with its line and its tokens. Inside a node, a context of a rule `--operands` names stands as one
token when it holds more than one, and a node of a rule `--flat` names keeps every token. A statement nested in a node is one
token, except NEXT SENTENCE, which keeps its two words because the format of IF prints them. Rule names are the grammar's,
comma-separated. A line whose edition, reference format or source cannot be read prints `"parsed": false` and no nodes.
The command exits 0, or 66 when the manifest does not exist.

## serve

`cobol serve` is one compiler process that answers many compile requests, so a program that compiles hundreds of sources pays
the compiler's start-up cost once. It reads one request per line on standard input and writes one answer per line on
standard output, both UTF-8 JSON. A request is `{"args": [...], "cwd": "...", "env": {...}}`: the arguments a `cobol` process
would be given, the directory it would run in, and its whole environment (omitted, the worker's own). A fourth member, `limit`,
is the most bytes that each output stream may hold (omitted, there is no limit). The answer is
`{"exit": N, "stdout": "<base64>", "stderr": "<base64>", "refused": null, "overflowed": false}`: the status and the two output
streams that process would have produced, as bytes, and the files it would have written appear in the request's directory.
`refused` is the reason when the worker did not serve the request, else `null`; `overflowed` is `true` when an output stream passed
`limit`, which ends the compile. Requests are answered one at a time,
each under its own directory and environment, and the worker ends at the end of its input. A request with `--run`, a nested
`serve`, or a line that is not a request is refused with status 64. The conformance harness's `run.py` uses it for the compiles of
the WiseOwl adapter; a worker that crashes or hangs ends only the request it was serving.
