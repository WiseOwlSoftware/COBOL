---
title: Environment variables
description: Every environment variable that the cobol command and a compiled program read, what it changes, the values it takes and its default.
sidebar:
  order: 11
---

This page lists every environment variable that Wise Owl COBOL reads. None is required. The compiler reads the first
one and the two directories of collation files, and `cobol mcs` reads `WISEOWL_COBOL_MCS`. The compiled program reads all
but the first when it runs, so you change how it runs without compiling it again.

A program reads a variable when it first needs it, and a later change has no effect on that run unit. Where a variable takes
a number, a date or one of a few words, any other value stops the run unit with a message that names the variable and the
values it takes. An external switch is the exception: any other value turns it off.

## The compiler

| Variable | What it sets | Values |
|---|---|---|
| `WISEOWL_COBOL_BACKEND` | the back end when the command line has no `--backend`; see [Choosing a back end](../command-line/#choosing-a-back-end) | `auto`, `csharp` (default), `srm`, `cecil`; any other value is a usage error |

A `>>DEFINE name AS PARAMETER` directive also reads the compiler's environment: the variable has the compilation
variable's name in uppercase letters (Annex A.1 item 49).

## Files

| Variable | What it sets | Values |
|---|---|---|
| `WISEOWL_COBOL_KEYCHECK` | whether an OPEN compares the keys the program declares for an indexed file with the keys the file was created with | `ON`, `1`, `TRUE` or `YES` (default): a difference is I-O status 39. `OFF`, `0`, `FALSE` or `NO`: the OPEN succeeds; it still compares the organization, the record type and the record sizes |
| `WISEOWL_COBOL_STORE_CACHE` | the most memory a program keeps the pages of its open indexed and relative files in, all files together, changed pages included. It takes only what makes the program read less from the disk, and a file that is not used gives its memory to the others. The program itself takes memory beside it: mostly 50 to 150 MB, and up to about 250 MB for a moment while it changes large files. The setting changes the speed, never the results | a number of bytes, with `K`, `M` or `G` for a unit; the default is an eighth of the memory of the machine or the container, at most `256M`, and a number below `1M` counts as `1M`. Any other text stops the run unit |
| `WISEOWL_COBOL_STORE_LOG` | how the statements that change an indexed or relative file are recorded in it | `MAPPED` (default): through shared memory where the disk allows it; on Windows only for a file that no other program may have open. `WRITTEN`: with a write to the file for each statement, which is slower. Choose it when a file is copied by sharing its blocks (`cp --reflink`, a copy on ReFS) while a program has it open, and the disk may become full: a program using shared memory then ends as if it were killed |
| `WISEOWL_COBOL_IO_TRACE` | the file that receives the [I-O status trace](#the-i-o-status-trace) | a file path; unset or empty, there is no trace |
| `WISEOWL_COBOL_SORT_MEMORY` | the most memory a SORT or MERGE statement keeps its records in; it writes the rest to temporary files | a number of bytes, with `K`, `M` or `G` for a unit; the default is `128M`, and a number below `64K` counts as `64K`. Any other text stops the run unit |
| `WISEOWL_COBOL_SORT_TMPDIR` | the directory of those temporary files | a directory path; the default is the temporary directory of the host |

### The I-O status trace

The trace shows which I-O statuses a program received and what it did next. Use it to find the statement that first failed
in a program that does not test its FILE STATUS items:

```bash
WISEOWL_COBOL_IO_TRACE=trace.log dotnet payroll.dll
```

The run adds lines to `trace.log`; it does not clear the file first. When the file cannot be written, the run unit ends with one message and exit status 1. The items of a line are separated by tab characters,
and the first item says what happened:

| First item | The other items |
|---|---|
| `status` | the file's path; the I-O status the program received; `1` for a status in which the standard lets the implementor choose what happens next, else `0`; the number of USE procedures that are running |
| `enter` | a USE procedure starts: the number that are running, this one included; the path of the file whose status started it, or `-` |
| `leave` | a USE procedure ended: the number that still run |
| `resume` | a RESUME statement runs: the number of USE procedures that are running |
| `display` | the program writes to standard output, which is redirected to a file or a pipe |
| `stop` | STOP RUN, or GOBACK in the main program, starts: the same number |
| `end` | the run unit ends: the same number |

A trace file that cannot be written stops the run unit.

## Locale and collation

| Variable | What it sets | Values |
|---|---|---|
| `WISEOWL_COBOL_USER_LOCALE` | the user default locale; see [Which locale is current](../locale-and-collation/#which-locale-is-current) | a locale name such as `es-ES`; the default is the culture of the process. A name that is not available ends the run unit with exit status 1 before its first statement |
| `WISEOWL_COBOL_SYSTEM_LOCALE` | the system default locale | a locale name, checked in the same way; the default is the installed UI culture of the host |
| `WISEOWL_COBOL_COLLATION_DIR` | a directory of your own collation files, `<tag>.tailor`, which the program searches before the ones it ships with | a directory path; unset, there is no such directory |
| `WISEOWL_COBOL_CLDR_DIR` | a directory of your own CLDR collation files, `<locale>.xml` or `<locale>.json`, which the program searches before the ones it ships with | a directory path; unset, there is no such directory |
| `WISEOWL_COBOL_COLLATION_CACHE` | how many collation keys the program keeps in memory for each collating sequence, so that it does not build the key of the same text twice | a number of keys, or `off`; the default is 8192 |
| `WISEOWL_COBOL_COLLATION_CACHE_EVICTION` | which keys the program drops when that memory is full | `lru` (default) drops the ones not used for the longest time, `fifo` the oldest |
| `WISEOWL_COBOL_COLLATION_WARMUP` | when the program loads its collation tables | `ON`, `1`, `TRUE` or `YES`: as the run unit starts. `OFF`, `0`, `FALSE` or `NO` (default): when it first needs them |

The cache and the time of loading change a program's speed, never its results. The compiler also searches the two directories, when
it checks the tables that an ORDER TABLE clause names.

## Clock, debugging and switches

| Variable | What it sets | Values |
|---|---|---|
| `WISEOWL_COBOL_CLOCK` | the date and time of the run unit, for a test that must give the same output each time: ACCEPT FROM DATE, DAY, DAY-OF-WEEK and TIME, `FUNCTION CURRENT-DATE` and the other functions that use the current date or time take it from here | a date and time, such as `2026-06-10T14:30:45.67` or `2026-06-10T14:30:45.67+02:30`; the default is the clock of the host |
| `WISEOWL_COBOL_DEBUG` | the object-time debug switch of COBOL-85, for a program compiled at `--std 85` with the WITH DEBUGGING MODE clause | `ON` (default) or `OFF`, which keeps every USE FOR DEBUGGING section from running |
| `WISEOWL_COBOL_<SWITCH-NAME>` | the state an external switch of the SPECIAL-NAMES paragraph has when the run unit starts: `SWITCH-1` is `WISEOWL_COBOL_SWITCH_1`, and `UPSI-0` is `WISEOWL_COBOL_UPSI_0`. The names are `SWITCH-0` to `SWITCH-36` and `UPSI-0` to `UPSI-7` | `ON`, `1` or `TRUE`; the switch is off for any other value and when the variable is unset |

## Screens

A program that shows a screen reads these when it executes its first ACCEPT or DISPLAY of a screen; see [Screens](../screens/#running-without-a-terminal).

| Variable | What it sets | Values |
|---|---|---|
| `WISEOWL_COBOL_TERMINAL` | which terminal the screens use | `auto` (default): the console when standard output is one. `vt`: the program writes its control sequences to standard output, whatever it is. `none`: no screen and no keyboard |
| `WISEOWL_COBOL_TERMINAL_SIZE` | the size of the screen when standard output is not a console | `<lines>x<columns>`, each from 1 to 999; the default is `24x80` |
| `WISEOWL_COBOL_SCREEN_DUMP` | a file to which the program appends its screen, as text, after every ACCEPT and DISPLAY of a screen | a file path; unset or empty, there is no dump |
| `NO_COLOR` | whether the screens have colors; many terminal programs read this variable | any value: the program leaves the colors out and keeps the other attributes; unset or empty, the screens have their colors |
| `TERM` | the type of the terminal; the operating system sets it | `dumb`: the program leaves the colors out |

## Communication and messaging

[Communication](../communication/) describes the facilities that these variables belong to.

| Variable | What it sets | Values |
|---|---|---|
| `WISEOWL_COBOL_MCS` | the directory of the message control system | a directory path; the default is the current directory |
| `WISEOWL_COBOL_MCS_BACKSTOP` | how long a `RECEIVE` of the communication facility waits before it looks for data again without a wake-up from the sender | a number of seconds from 1 to 86400, or `infinite`; the default is 30 |
| `WISEOWL_COBOL_MCS_SERVER` | the server name whose requests this run unit receives | a name; unset, the run unit is not a server |
| `WISEOWL_COBOL_MCS_SCHEDULED` | the names a CD with the INITIAL clause holds when the program starts; the process that starts the program sets it | the levels of a queue, separated by `/`, or the name of a terminal; unset, the names are spaces |
| `WISEOWL_COBOL_MCS_NOTIFY` | how a server tells the program that started it that it is ready; the runtime sets it, and you do not | the path of a socket |
| `WISEOWL_COBOL_MCS_LOG` | where a server that a program started writes its output; the runtime sets it, and you do not | a file path |
| `XDG_RUNTIME_DIR` | on Linux and macOS, the directory that holds the sockets of the two facilities; the operating system sets it | a directory path; `/tmp` when it is unset, does not exist or is too long |
