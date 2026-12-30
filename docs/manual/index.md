---
title: Wise Owl COBOL
description: The user manual for the Wise Owl COBOL compiler, which translates ISO/IEC 1989:2023 COBOL (and the 1985, 2002 and 2014 editions) to .NET assemblies.
sidebar:
  order: 0
---

Wise Owl COBOL compiles COBOL to .NET. You write a COBOL program, the `cobol` command translates it to C# and Roslyn
builds that C# into an ordinary .NET assembly, and you run the assembly with `dotnet` or call it from a .NET program.
The compiler implements ISO/IEC 1989:2023 and, selected with `--std`, the 1985, 2002 and 2014 editions.

This manual is the user documentation that ISO/IEC 1989:2023 clause 4.2.16 requires of an implementation. That clause
names seven others (4.2.3, 4.2.4, 4.2.5, 4.2.6, 4.2.10, 4.2.12 and 4.2.13), and the table below says where each is
answered.

## Where to start

| If you want to | Read |
|---|---|
| install the compiler | [Install](install/) |
| compile and run a first program, and one that reads a file | [Getting started](getting-started/) |
| build a small application step by step: a data file, a report and a C# caller | [Tutorial](tutorial/data-file/) |
| choose the edition of COBOL for a program | [Editions](user-guide/editions/#which-edition-to-choose) |
| use the `cobol` command, its options and its editions | [User guide](user-guide/command-line/) |
| build a project of several COBOL sources, or COBOL and C# together, with `dotnet build` | [Building with MSBuild](msbuild/) |
| look up a command-line option | [Command-line reference](reference/command-line/) |
| see what each edition introduces, removes or calls obsolete | [Edition matrix](reference/editions/) |
| change how the compiler or a compiled program runs, without compiling again | [Environment variables](user-guide/environment-variables/) |
| look up a language element, its rules and what Wise Owl COBOL does with them | [Language reference](reference/language/); for COBOL-85, the [COBOL-85 language reference](reference/1985/) |
| understand a diagnostic and fix its cause | [Diagnostics reference](reference/diagnostics/) |
| understand the message of a program that ended abnormally | [Run-time messages](reference/run-time-messages/) |
| look up an exception condition | [Exception conditions](reference/exception-conditions/) |
| choose a file organization, or look up an I-O status | [File types](user-guide/file-types/) |
| understand floating-point items in arithmetic, and get exact results | [Floating-point items](user-guide/floating-point/) |
| find the statement that went wrong | [Find an error in a program](user-guide/debugging/) |
| show a screen and read what an operator types into it | [Screens](user-guide/screens/) |
| know how long an expression may be and how deep statements may nest | [Limits of the compiler](user-guide/limits/) |
| call a COBOL program from C#, F# or Visual Basic | [.NET interoperability](dotnet-interop/) |
| call a program or function compiled in another compilation | [Separately compiled units](separately-compiled-units/) |
| run a program on another machine, under a scheduler or in a container, or upgrade the runtime library | [Deployment](deployment/) |
| move a program from IBM Enterprise COBOL, Micro Focus or GnuCOBOL | [Migrating](migrating/) |
| see what changed in a release | [Release notes](release-notes/) |
| report a problem in the compiler or in this manual | [Report a problem](report-a-problem/) |

## Where each documentation obligation is answered

| Clause | Subject | Answered in |
|---|---|---|
| 4.2.3 | Interaction with non-COBOL runtime modules | [.NET interoperability](dotnet-interop/) |
| 4.2.4 | Interaction between COBOL implementations | [Migrating](migrating/#interaction-between-cobol-implementations-clause-424) |
| 4.2.5 | Implementor-defined language elements | the conformance statement, section 7 (Annex A.1 register); each [language reference](reference/language/) entry's *Wise Owl COBOL specifics* |
| 4.2.6 | Processor-dependent language elements | the conformance statement, sections 2 and 4 |
| 4.2.10 | Nonstandard extensions | the conformance statement, section 3.2; [Editions](user-guide/editions/) for `--flag-extensions` |
| 4.2.12, 4.2.13 | Archaic and obsolete elements | [Edition matrix](reference/editions/#archaic-and-obsolete); [Editions](user-guide/editions/) |

The conformance statement records every choice the standard leaves to the implementor and what Wise Owl COBOL does
with it. The manual on the web site has a page for each of its sections and decisions, and the packages of the compiler and
of the runtime library hold the whole statement as one file, `CONFORMANCE.md` in the package's `docs` directory. When a page
names a section or an entry of the statement, look for that number there. Each entry of the
[language reference](reference/language/) and of the [COBOL-85 language reference](reference/1985/) prints the statement's entries for its rules under *Wise Owl COBOL
specifics*, and each page of the [diagnostics reference](reference/diagnostics/) names the rule its diagnostic
enforces.

## How this manual is built

The manual belongs to one version of the compiler and describes that version. The compiler's own tests compile and run the
programs that the pages print, and compare what they print with the output shown. The language and diagnostics references are
generated from the standard and the compiler's own diagnostics, with written explanations and examples, and the appendices
reproduce the four editions of the standard. A statement about behavior cites the clause of ISO/IEC 1989:2023
that defines it, or the determination in the conformance statement where the standard leaves the choice to the
implementor.
