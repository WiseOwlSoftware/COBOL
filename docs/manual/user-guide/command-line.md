---
title: The cobol command
description: The cobol command line, its options, the files it writes, what it prints and the exit statuses it returns.
sidebar:
  order: 1
---

```text
cobol <source>... [options]
cobol --explain <code>
cobol check-batch <manifest>
cobol points-batch <manifest> --frames <rules> --operands <rules> [--flat <rules>]
cobol serve
cobol mcs status [--mcs <directory>]
cobol mcs reset [--mcs <directory>]
cobol vscode install [--editor <file>] [--force]
cobol vscode uninstall [--editor <file>]
```

`cobol` compiles one COBOL compilation group, the source files named by `<source>`, to a .NET assembly. The default
output is the first source's path with the extension `.dll`. Every value option accepts both the form `--output out.dll` and
the form `--output=out.dll`.

## Options

The [command-line reference](../../reference/command-line/) lists every option with its help text; `cobol --help` prints
the same. The options that decide which source is accepted are `--std`, `--permissive` and `--strict` (see
[Editions](../editions/#source-outside-the-standard)). Those that change what a compiled program means are `--std`, `--compat` (see [Programs written for GnuCOBOL](../../migrating/#programs-written-for-gnucobol)), `--source-format` and `--copy` (see [Source format and COPY libraries](../source-format/)),
and the two representation options below.

### Choosing a back end

`--backend` selects how the assembly is generated; every back end writes the same kind of assembly, runs on the same
runtime library and produces the same output for a program it compiles.

| `--backend` | How the assembly is made |
|---|---|
| `auto` | the default back end, which is `csharp` |
| `csharp` (default) | the compiler writes C# (`hello.g.cs`) and Roslyn compiles it; it compiles every program |
| `srm` | the compiler writes the intermediate language directly with System.Reflection.Metadata; no C# and no `.g.cs` |
| `cecil` | the same with Mono.Cecil |

The `--timings` line and the listing name the back end that a compilation used.

The three back ends compile the same programs. If `srm` or `cecil` meets a construct that it does not compile, it writes no file,
reports the construct as `CIL0001` with the name of the back end, and ends with exit status 69.
Nothing is compiled another way; recompile with `--backend csharp`. A value other than the four names is a usage error
that lists them.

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
signed item without `SIGN IS SEPARATE` (usage `DISPLAY` or `NATIONAL`) were compiled with different values, Wise Owl COBOL
does not run them together: the compiler refuses the `REPOSITORY` entry that names the other module
([COBOL9742](../../reference/diagnostics/cobol9742/)), and a `CALL` of its program takes the `ON EXCEPTION` phrase or ends the run
with a message that names both options. A module whose signs are all `SEPARATE`, binary or packed runs with either.

A data file does not record the convention its records were written with. Read a file with programs compiled as the ones
that wrote it, or describe the signed items of a file you exchange with `SIGN IS TRAILING SEPARATE`.

`--numeric-display decimal` (the default) shows a numeric item with its decimal point and a leading sign, so
`PIC S9(5)V99 COMP-3` holding -12.5 displays as `-00012.50`. `--numeric-display digits` shows the digit image
instead.

### Arguments in a file

`cobol @app.rsp` takes the arguments that the file `app.rsp` holds, in place of its name:

```text
# the payroll program
main.cob rates.cob -o "out dir/payroll.dll"
--copy copybooks
```

White space and line ends separate the arguments, and a line that begins with `#` is a comment. An argument between quotation marks
can hold both; a quotation mark in it is written twice. The file can name another one, `@more.rsp`, but not itself. To give an argument that begins with `@`,
write it in a file between quotation marks, or together with its option: `--copy=@books`.

### Several sources

`cobol main.cob rates.cob report.cob -o app.dll` compiles the three into one assembly. A `CALL` finds the programs of all of
them, a `REPOSITORY` paragraph can name their functions and classes, and one module is deployed.

Each source is read as though it were compiled alone. It starts in the reference format `--source-format` names, and no
directive, `REPLACE` statement or compilation variable of one source reaches another. The last program of a source may
omit its end marker; a function always has one. The order of the sources on the command line decides one thing, the main program: it is the first program of the first
source that has one. `--main NAME` names another, and `--library` makes an assembly that starts none.

A `>>COBOL-WORDS` directive changes the words of the whole compilation group, so the sources of one compilation must have the
same ones; write them in a copybook.

Sources may name each other's functions, classes and programs in their `REPOSITORY` paragraphs in any order, and in a circle. Within one source
the standard wants a definition or a prototype before the paragraph that names it (ISO section 12.3.8). With `--repository-update off` that
holds for the sources too, in the order of the command line.

To build projects of many sources with the .NET SDK, see [Building with MSBuild](../../msbuild/).

### Warnings as errors

`--warning-as-error COBOL2187` treats that warning as an error, and `--warning-as-error all` every warning: the compilation ends with
status 65 and writes no assembly. `--warning-not-as-error` keeps one a warning under `all`. The names are the ones `--suppress` takes.

## Output files

For `cobol hello.cob -o out/hello.dll` the files `hello.dll`, `hello.pdb` (its debugging symbols: one sequence point per COBOL
statement, at the line and column it is written, so a .NET debugger steps through the COBOL source), `hello.runtimeconfig.json`,
`WiseOwl.Cobol.Runtime.dll` and `hello.g.cs` are written to `out/`, and with a listing (the default at `--std 85`) `hello.lst` too. A compilation group with no main program (one that holds only
functions, classes or prototypes, or one compiled with `--library`) is a library: it writes no `.runtimeconfig.json`, `--run` does not apply to it (exit status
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
| 1 | a usage error: the command does not have the option, the option does not take the value, two options do not go together, an option that takes one value is given twice, a file named with `@` cannot be read, or the command names no source. The command prints what is wrong and the options, and compiles nothing |
| 64 | `--run` was given for a library, which has no main program to run; or `--explain` was given a code that has no page; or a `serve` worker refused the request |
| 65 | the source is wrong: a parse error or a conformance or binding diagnostic, or a warning that `--warning-as-error` names; or `--main` names a program the sources do not define |
| 66 | a source file, a resource or the key file was not found or cannot be read (another program has it open, or you have no permission), or the key file holds no key that can sign; or `cobol mcs` was given a directory that does not exist |
| 69 | the selected back end does not compile a construct the program uses (`--backend srm` or `--backend cecil`; diagnostic `CIL0001`, which names the construct): the source is correct, and `--backend csharp` compiles it; or `cobol vscode` found no editor, or did not change one it found |
| 70 | an internal error, a fault of the compiler and not of the source: the C# the compiler generated was refused by Roslyn, or a compiler pass threw an exception (the output begins `internal compiler error:`, names the pass and prints the exception with its stack) |
| 71 | the system had no memory left for the compiler (the output begins `cobol: out of memory:`). Neither the source nor the compiler is at fault: end other programs or compile fewer sources at a time, and run the command again |
| 72 | the compiler's own files are not whole: its runtime library or a reference assembly is missing or damaged. The message names the file; install the compiler again |
| 73 | the output cannot be written: the path names no file in a directory (a device such as `NUL`, which `/dev/null` becomes in a Windows POSIX shell, or a volume root), or no assembly (its file name does not end in `.dll` or `.exe`, or the name before that is empty, begins with a space or has a colon, a semicolon or a backslash); the output has the name of an assembly of .NET (such as `System.Data` or `netstandard`) or of the COBOL runtime, which .NET would load in its place; a file the compile would write is one it reads (the source, a copybook, a referenced assembly, a response file) or another of its outputs, and then nothing is written; or the file system refuses a file the compile writes |
| 74 | `cobol mcs`: the store `mcs.store` cannot be read or written, or its file system cannot lock it |
| 75 | `cobol mcs reset`: a program has the message control system open, so nothing was changed; try again when it has ended |

With `--run` the status is the program's own: the value of the `STATUS n` of a `STOP RUN` (or of a main program's
`GOBACK` in COBOL 2023), whether `WITH ERROR` or `WITH NORMAL` precedes it; 1 for `WITH ERROR` with no status and for
an abnormal termination; 0 otherwise. A .NET host that starts the program itself receives the same information.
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
optional. The command prints `source<TAB>std<TAB>PASS` or `FAIL` for each line, in the manifest's order, and exits 0. The line ends with
the entry's `nist-name` and `permissive` fields where the manifest has them, so two entries for one source and edition can be told apart.
A source that is missing or cannot be read is a `FAIL` and ends no other entry. The command exits 66 when the manifest itself cannot be read.

## points-batch

`cobol points-batch <manifest> --frames <rules> --operands <rules> [--flat <rules>]` parses many sources in one process
and prints what the parse holds, which is how the conformance suite measures which general-format alternatives its
tests write. Each manifest line is `source<TAB>std<TAB>source-format`. For each line the command prints one JSON line,
`{"source", "std", "parsed", "nodes"}`, in the manifest's order: `nodes` lists every parse node of the grammar rules
`--frames` names, each with its line and its tokens. Inside a node, a context of a rule `--operands` names stands as one
token when it holds more than one, and a node of a rule `--flat` names keeps every token. A statement nested in a node is one
token, except NEXT SENTENCE, which keeps its two words because the format of IF prints them. Rule names are the grammar's,
comma-separated. A line whose edition, reference format or source cannot be read prints `"parsed": false` and no nodes.
The command exits 0, or 66 when the manifest cannot be read.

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
the Wise Owl adapter; a worker that crashes or hangs ends only the request it was serving.

## vscode

`cobol vscode install` gives Visual Studio Code the syntax coloring of COBOL source, an extension that comes with the
compiler: files named `.cob`, `.cbl`, `.cobol` and `.cpy`, in fixed and free form, at every edition. It finds Visual Studio Code,
its Insiders edition and VSCodium on `PATH` or in their usual folders and gives each one the extension; `--editor` names the
command of another installation, by its file or by its name on `PATH`. An editor that asks a question gets no answer, and one
that does not end within five minutes is stopped; the message says what it printed. Your settings stay as they are. `cobol vscode uninstall` removes the extension. After
an update of the compiler, `cobol vscode install` brings the extension of the new version.

When no editor is found, the message names the extension's file, `wiseowl-cobol.vsix`: in the editor's Extensions view, choose
*Install from VSIX...* and that file.

In the Windows Subsystem for Linux, `PATH` holds the Visual Studio Code of Windows, which takes a file of Linux only when it has
its WSL extension. Without that, run `cobol vscode install` in Windows.

An editor that already has another COBOL extension is not changed, because the two compete for the same files and the
editor lets one of them win. `--force` installs this one beside the other.

The form of a source needs no setting: its first line that is not blank decides, and `>>SOURCE FORMAT` decides from its line
on. The coloring knows neither the edition nor the options of a compile, so a word that only some editions reserve
is colored as a keyword everywhere.
