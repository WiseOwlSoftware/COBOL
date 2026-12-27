---
title: Find an error in a program
description: How to read a compiler message, find the statement that ended a program, switch on the checks of the standard, trace the files, and step through COBOL source with a .NET debugger.
sidebar:
  order: 15
---

## The program does not compile

A compiler message names the file, the line, the column and a code. `cobol --explain` prints the page of the code: its cause, how to
fix it and, for most codes, an example:

```bash
cobol --explain COBOL1639
```

When a source uses COPY or REPLACE, ask for a [listing](../listing/): it shows the library text where it is copied, the text after
each replacement, and each message under its line. `--listing-sections all` adds a cross-reference and a map of the data items with
their offsets and lengths.

## The program ends with a message

A run unit that a fatal condition ends writes the condition, and the statement that raised it, to the standard error stream. The exit status
is 1. The statement is known when the `.pdb` file is beside the program: copy the `.pdb` files with the assemblies.
[Where the run unit ended](../run-units/#where-the-run-unit-ended) describes the message.

## The program gives a wrong result

The checks of the standard are off until a program asks for them, so invalid data can give a wrong result with no message. This program
switches every check on. `QUANTITY` holds the characters `1A5`, which are no number:

```cobol title="prices.cob" edition=2023 format=fixed exit=1
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRICES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INPUT-FIELD   PIC X(3) VALUE "1A5".
       01 QUANTITY REDEFINES INPUT-FIELD PIC 9(3).
       01 PRICE         PIC 9(3)V99 VALUE 2.50.
       01 TOTAL         PIC 9(5)V99.
       PROCEDURE DIVISION.
           MULTIPLY QUANTITY BY PRICE GIVING TOTAL
           DISPLAY "total " TOTAL
           STOP RUN.
```

It ends at the MULTIPLY statement:

```text title="Standard error"
abnormal run-unit termination: EC-DATA-INCOMPATIBLE (fatal): the content of a numeric sending item is not valid for its data description (ISO §2023:14.6.13.2 GR2 — it would evaluate to false in a numeric class condition)
   at prices.cob(11,12) in program PRICES
```

Without the first line it prints `total 00037.50`. The directive needs COBOL 2002 or later. The checks take time in each statement;
name fewer conditions, such as `EC-BOUND-SUBSCRIPT`, to check less. [Exceptions and checking](../exceptions/) shows how a program
handles a condition itself.

## A file statement fails

A program that does not test its FILE STATUS items can continue after a failed OPEN or READ with old data. The
[I-O status trace](../environment-variables/#the-i-o-status-trace) records every status the program received, with no change to the
program:

```bash
WISEOWL_COBOL_IO_TRACE=trace.log dotnet payroll.dll
```

[File types](../file-types/#i-o-status) lists the statuses.

## Step through the source

Every compile writes the debugging symbols of the program to a portable `.pdb` file, with one stopping place for each COBOL statement.
A debugger for .NET stops at a statement of the `.cob` file or the copybook, and its call stack holds the COBOL programs. The
symbols name each source file relative to the directory of the main source; point the debugger's source path at that directory if it
does not find the files. The C# that the compiler wrote is not needed for this.

A COBOL item is a native .NET field or a field of a `record struct`, so the debugger shows it with the .NET value of its type. The data
map of the listing (`--listing-sections data-map`) names the field and the .NET type of each item.

[The object-code map and the object code](../listing/#the-object-code-map-and-the-object-code) shows which instructions belong to a
statement.
