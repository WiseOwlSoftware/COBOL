---
title: Getting started
description: Write, compile and run a first COBOL program, read a compiler error, and see what the compiler produced.
sidebar:
  order: 2
---

This page takes a program from source to a running assembly. It assumes you have finished [Install](../install/).

## Write a program

Save this as `hello.cob`. It is in fixed reference format, the default: the program text sits in columns 8 to 72, and
column 7 is the indicator area.

```cobol title="hello.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HELLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GREETING PIC X(20) VALUE "Hello from COBOL".
       PROCEDURE DIVISION.
           DISPLAY GREETING
           STOP RUN.
```

### Compile and run it

```bash
cobol hello.cob -o hello.dll
dotnet hello.dll
```

The program prints its greeting, padded with spaces to the 20 character positions of `GREETING`:

```text title="Output"
Hello from COBOL
```

`cobol hello.cob --run` compiles and then runs the program in one step. The command's exit status is the program's:
write `STOP RUN WITH ERROR STATUS 3` in the program, and `cobol hello.cob --run` exits with 3, as `dotnet hello.dll` does.

## What the compiler produced

The compile wrote five files:

| File | What it is |
|---|---|
| `hello.dll` | the program, a .NET assembly |
| `hello.pdb` | the debugging symbols: a .NET debugger uses them to step through the COBOL source |
| `hello.runtimeconfig.json` | the file `dotnet` reads to find the .NET 11 runtime |
| `WiseOwl.Cobol.Runtime.dll` | the COBOL runtime library the program calls |
| `hello.g.cs` | the C# the compiler generated, which Roslyn built into `hello.dll` (the default back end, `--backend csharp`, always writes it; `srm` and `cecil` write IL directly and no `.g.cs`) |

Open `hello.g.cs` to see how your program maps to .NET: a COBOL record becomes a `record struct` and an elementary
item becomes a native field. To run the program on another machine, copy `hello.dll`, `hello.runtimeconfig.json` and
`WiseOwl.Cobol.Runtime.dll` together.

The runtime library beside the program is the one for the platform you compiled on. `hello.dll` itself runs on every platform.
When the other machine is of another platform, put that platform's runtime library beside it: the compiler's directory holds one
for each, `ReadyToRun/win-x64/WiseOwl.Cobol.Runtime.dll` for Windows x64 and `ReadyToRun/linux-x64/WiseOwl.Cobol.Runtime.dll` for
Linux x64. For any other platform, compile the program there. With the wrong one the program ends at once: with a
`System.BadImageFormatException` on Linux, with a `System.IO.FileNotFoundException` on Windows.

## Read a compiler message

Change `DISPLAY GREETING` to `DISPLAY GREETINGS` and compile again:

```text title="Compiler output"
  hello.cob(7,20): error COBOL1639: 'GREETINGS' is not defined — no declaration in this source element gives the name 'GREETINGS', so the statement's reference identifies no resource (ISO §2023:8.4.2.1: "a statement shall contain a reference that uniquely identifies that resource"). Check the spelling, or declare the item. (https://www.wiseowlsoftware.com/cobol/docs/next/reference/diagnostics/cobol1639/)
```

A message names the file, the line and column, the severity (`error` or `warning`), a diagnostic code (`COBOL`
followed by four digits) and the reason, usually with the clause of the standard that requires it. It ends with the
address of the code's page in the diagnostics reference, and `cobol --explain COBOL1639` prints the same page in the
terminal. The compile stops with exit status 65 and writes no assembly.
[The `cobol` command](../user-guide/command-line/) lists the exit statuses.

## A program that reads a file

This program reads a text file of orders, one per line, and prints their total. Save it as `total.cob`:

```cobol title="total.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOTAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ORDERS ASSIGN TO "orders.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ORDERS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD ORDERS.
       01 ORDER-LINE.
          05 CUSTOMER   PIC X(10).
          05 AMOUNT     PIC 9(4)V99.
       WORKING-STORAGE SECTION.
       01 ORDERS-STATUS PIC XX.
       01 AT-END-FLAG   PIC X VALUE "N".
       01 TOTAL-AMOUNT  PIC 9(6)V99 VALUE 0.
       01 TOTAL-LINE    PIC ZZZ,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           OPEN INPUT ORDERS
           IF ORDERS-STATUS NOT = "00"
               DISPLAY "orders.txt: I-O status " ORDERS-STATUS
               STOP RUN WITH ERROR STATUS 1
           END-IF
           PERFORM UNTIL AT-END-FLAG = "Y"
               READ ORDERS
                   AT END
                       MOVE "Y" TO AT-END-FLAG
                   NOT AT END
                       DISPLAY CUSTOMER " " AMOUNT
                       ADD AMOUNT TO TOTAL-AMOUNT
               END-READ
           END-PERFORM
           CLOSE ORDERS
           MOVE TOTAL-AMOUNT TO TOTAL-LINE
           DISPLAY "Total " TOTAL-LINE
           STOP RUN.
```

Save this as `orders.txt` in the same directory. Each line has a customer in 10 positions and an amount in 6 digits; `V99` in the
program says that the last two are the cents, so the file holds no decimal point.

```text title="orders.txt"
Adams     001250
Baker     120000
```

`cobol total.cob --run` prints:

```text title="Output"
Adams      0012.50
Baker      1200.00
Total   1,212.50
```

The program finds `orders.txt` in the current directory. When the file is not there, OPEN sets `ORDERS-STATUS` to `35`, and
the program prints it and ends with exit status 1. [File types](../user-guide/file-types/) describes the other kinds of file and
lists the statuses.

## Next

- The [tutorial](../tutorial/data-file/) builds a small application: a data file, a report and a C# caller.
- [The `cobol` command](../user-guide/command-line/) describes every option.
- [Building with MSBuild](../msbuild/) makes a project of your sources, which `dotnet build` and `dotnet run` build.
- [Editions](../user-guide/editions/) explains `--std`, which selects COBOL 1985, 2002, 2014 or 2023, and how to choose one. The programs on
  this page are COBOL 2023, the default. COBOL 1985 needs a paragraph-name before the first statement, so `--std 85` refuses `hello.cob`.
- [Source format and COPY libraries](../user-guide/source-format/) covers free-form source and copybooks.
- [Find an error in a program](../user-guide/debugging/) shows how to find the statement that went wrong.
- [Deployment](../deployment/) says how to run a program on another machine.
- [.NET interoperability](../dotnet-interop/) shows how to call a COBOL program from a C# program.
