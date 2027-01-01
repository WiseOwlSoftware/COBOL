---
title: Run units and STOP RUN
description: What a run unit is, how a program run by cobol or called from a .NET host begins and ends one, and what STOP RUN and a fatal exception do to a host.
sidebar:
  order: 4
---

A run unit is the set of programs that run together with the files, EXTERNAL items, switches and locale they share.
Every program has one WORKING-STORAGE per run unit, and it keeps its last-used state from call to call until the
run unit ends or the program is canceled (an INITIAL program is initialized on every call).

## A program run on its own

A program built by `cobol` and started with `dotnet program.dll`, or with `cobol --run`, begins its own run unit when
`Main` starts. When the run unit ends, the process ends with the run unit's exit status:

| Ending | Process exit status |
|---|---|
| the main program's GOBACK, EXIT PROGRAM or `STOP RUN`, with no phrase, or with `WITH NORMAL` and no status | 0 |
| the same with no phrase, when the end of the run unit could not write the last records of a file ([Files](../files/#closing-files)) | 1 |
| `STOP RUN` with a `STATUS n`, after `WITH ERROR` or `WITH NORMAL` | n, whichever of ERROR or NORMAL was written |
| `STOP RUN WITH ERROR`, with no status | 1 |
| `STOP RUN n`, `STOP RUN RETURNING n` (an extension) | n |
| the main program's GOBACK or `STOP RUN` with none of these, after a value was moved to `RETURN-CODE` (an extension) | that value |
| a fatal exception condition (an abnormal termination) | 1 |

A status value, when one is present, wins over ERROR and NORMAL: `STOP RUN WITH ERROR STATUS 0` ends with 0 and
`STOP RUN WITH NORMAL STATUS 7` ends with 7. A main program's `GOBACK` takes the same phrases in COBOL 2023
(`GOBACK WITH NORMAL STATUS 4` ends with 4). COBOL-85 has `STOP RUN` without these phrases. The status is an integer; an alphanumeric operand is read as the digits it holds (`STATUS "007"` is 7, `STATUS "ABEND"` is 0), a
value beyond the 32-bit range is clamped to it, and a POSIX host keeps only the low 8 bits of what it receives
(`STATUS 300` ends with 44). This is the determination for Annex A.1 item 192 in the conformance statement.

A normal ending performs the actions of ISO/IEC 1989:2023 section 14.6.11, including an implicit CLOSE for every file
that is open (general rule 2). Section 14.6.12 requires the operating system to indicate an abnormal termination when
it can, which the status 1 does. A fatal exception writes its name and reason to the standard error stream, for
example:

```text
abnormal run-unit termination: EC-BOUND-SUBSCRIPT (fatal): subscript 5 is outside 1..3 (ISO §2023:8.4.2.3.4 GR2)
   at pick.cob(14,12) in program PICK
   called from orders.cob(31,12) in program ORDERS
```

### Where the run unit ended

The first line is the condition. The lines below it name the statement at fault and then, one line each, the statement that activated its program, function or
method, up to the main program:

- A place is a source file, a line and a column, as in the compiler's messages. The file is written relative to the directory of the program's source, and a
  statement of a copybook is in the copybook.
- A method is named with its class (`method RUN-IT of class TOOL`), and a property's with its property (`the GET method of property AMOUNT of class ACCT`).
- After 20 activating statements the list ends with `and others`.

The compiler writes the places to `<program>.pdb`, beside `<program>.dll`. Deploy the two together to have them: a program without its `.pdb` file runs the same,
and its report names the program and no statement, or is the first line alone when no program has one. The file is read when a run unit ends abnormally, and at no
other time, so it costs a running program nothing.

In a procedure that ran often enough for .NET to compile it again for speed, the exact statement is sometimes not recorded. The report then says what is known:
`in program PICK, in a procedure executed by pick.cob(12,12)` names the PERFORM.

## The environment and the command line

These are extensions, in the form GnuCOBOL and Micro Focus have them. The standard has no way to read either.

| Statement | What it does |
|---|---|
| `ACCEPT X FROM ENVIRONMENT "HOME"` | the value of the environment variable that a literal or an identifier names |
| `DISPLAY "HOME" UPON ENVIRONMENT-NAME` | names a variable for the two statements below |
| `ACCEPT X FROM ENVIRONMENT-VALUE` | the value of that variable |
| `DISPLAY X UPON ENVIRONMENT-VALUE` | sets that variable for this process and the ones it starts |
| `ACCEPT X FROM COMMAND-LINE` | all arguments, with one space between two |
| `ACCEPT N FROM ARGUMENT-NUMBER` | the number of arguments |
| `ACCEPT X FROM ARGUMENT-VALUE` | the next argument, the first one at first |
| `DISPLAY 2 UPON ARGUMENT-NUMBER` | makes the second argument the next one |

The receiver takes the value as a `MOVE` gives it, so a numeric item takes a number. Each statement can have `ON EXCEPTION` and `NOT ON
EXCEPTION`: the exception is that there is no such variable or no such argument.

```cobol
ACCEPT WORK-DIR FROM ENVIRONMENT "WORKDIR"
    ON EXCEPTION MOVE "/tmp" TO WORK-DIR
END-ACCEPT
```

Under a .NET host the command line is the host's. The position in the arguments and the named variable belong to the run unit.

## A program called from a .NET host

A .NET program that calls a COBOL program begins its run unit with `RunUnit.Run`, and the COBOL program ends it
without ending the host. In a host, a `STOP RUN`, and a fatal condition that terminates the run unit, end the run unit
only. The compiler's runtime performs the section 14.6.11 actions (every file of the run unit is closed), starts a new
run unit as the host's current one, and throws one documented, catchable exception,
`WiseOwl.Cobol.Runtime.Control.RunUnitEndedException`. Its `ExitStatus` is the `STOP RUN` status, or 1 for an abnormal
termination, and its `Abnormal` property says which kind of ending it was. The runtime never calls `Environment.Exit`,
and no other exception type reaches the host for a run-unit ending. This is the determination for Annex A.1 item 167
in the conformance statement. Section 14.9.42.4 general rule 6 says that "control is transferred to the operating
system" when the run unit terminates, and for a COBOL program called from .NET the host is that system's counterpart.

Given this COBOL program, which counts its activations in WORKING-STORAGE and ends the run unit on the second:

```cobol title="stopper.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPPER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CALLS PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO CALLS
           DISPLAY "call number " CALLS
           IF CALLS = 2
               STOP RUN WITH ERROR STATUS 7
           END-IF
           GOBACK.
```

this C# host

```csharp title="Host.cs"
using System;
using WiseOwl.Cobol.Runtime.Control;

try
{
    RunUnit.Run(_ =>
    {
        Cobol.stopper.STOPPER.Call();   // call number 1: GOBACK returns here
        Cobol.stopper.STOPPER.Call();   // call number 2: STOP RUN ends the run unit
        Console.WriteLine("not reached");
    });
}
catch (RunUnitEndedException ended)
{
    Console.WriteLine($"run unit ended: status {ended.ExitStatus}, abnormal {ended.Abnormal}");
}
RunUnit.Run(_ =>
{
    Cobol.stopper.STOPPER.Call();       // a new run unit: call number 1 again
});
Console.WriteLine("host continues");
```

prints

```text title="Output"
call number 1
call number 2
run unit ended: status 7, abnormal False
call number 1
host continues
```

The host's `Cobol.stopper.STOPPER.Call` is the generated host entry; see [.NET interoperability](../../dotnet-interop/)
for it and for how to build such a host. A call made outside `RunUnit.Run` joins the run unit current for the host's
execution context, and that run unit ends at process exit.

### Several run units in one process

A host can run any number of run units, one after another or at the same time. Each `RunUnit.Run` begins a run unit of
its own, and section 14.6.1 calls a run unit "an independent entity", so none of these is shared between two of them:

- the WORKING-STORAGE of every program and function, factory objects and instance objects, and allocated storage;
- EXTERNAL items and external switches;
- file connectors with their open modes, positions and record locks, sort files, and open transactions;
- the locale, the FUNCTION RANDOM sequence, the last exception and the termination status.

To run them at the same time, give each its own thread or task and its own `RunUnit.Run`:

```csharp
Parallel.ForEach(orders, order =>
    RunUnit.Run(_ => order.Total = Cobol.pricing.PRICING.Call(order.Quantity)));
```

One run unit executes one statement at a time. The current run unit follows the .NET execution context, so a task started
inside the body of `RunUnit.Run` belongs to that run unit. Such a task may call a COBOL program while the body waits for it,
but two calls at the same moment in one run unit are not supported.

What belongs to the process is common to its run units, as it is to any .NET code:

- The standard streams. A `DISPLAY` writes to `Console.Out`, and an `ACCEPT` takes the next line of `Console.In`,
  whichever run unit executes it.
- The current directory and the environment variables. The current directory is where a file-name without a directory is.
  The runtime reads an environment variable when it needs it and never sets one.
- The files themselves. Two run units that open one file, in one process or in two, are subject to the sharing mode and
  the record locks of that file ([Files](../files/)). Each has transactions of its own: a COMMIT or ROLLBACK concerns the changes of
  its run unit, and the end of the run unit commits them, or rolls them back when the end is abnormal ([Transactions](../files/#transactions)).
- The process exit code. Only a program's own `Main` sets it. A host that calls the generated entries reads the status from
  `RunUnitEndedException` or `RunUnit.ExitStatus`.
