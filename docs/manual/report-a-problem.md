---
title: Report a problem
description: Where to report a crash, a wrong result or a wrong message of the compiler, and what to put in the report.
sidebar:
  order: 9
---

Report problems as [issues on GitHub](https://github.com/WiseOwlSoftware/COBOL/issues/new/choose). You need a free GitHub account. The
page offers a form for each kind of problem:

| What happened | Form |
|---|---|
| the compiler printed `internal compiler error:`, or it never finished | Compiler crash |
| the program compiled, but it printed or did the wrong thing | Wrong output |
| the compiler refused a valid program, accepted an invalid one, or gave a wrong message | Valid program refused, or invalid program accepted |
| something is missing or hard to use, or this manual is wrong | Feature or tooling request |

**Issues are public.** Leave out code and data that you may not share. A small program that you wrote to show the problem is
better than the original.

## What to put in the report

- The program, complete, with its copybooks and any input file it reads. The shorter it is, the sooner the cause is found.
- The command you ran, with its options.
- What you expected, and what you got. Copy the whole output.
- The output of `cobol --version`, and your operating system.

You do not need to know the clause of the COBOL standard. If you do, cite it.

Before you report a program that the compiler refuses, read the page of its message: `cobol --explain COBOL1639` prints the one
for `COBOL1639`. A program written for IBM Enterprise COBOL, Micro Focus or GnuCOBOL may use an extension that is not part of
standard COBOL; see [Migrating](../migrating/).

## Security problems

Do not open an issue for a security problem. Report it privately, as the
[security policy](https://github.com/WiseOwlSoftware/COBOL/blob/main/SECURITY.md) says.
