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
| a fatal exception condition (an abnormal termination) | 1 |

A status value, when one is present, wins over ERROR and NORMAL: `STOP RUN WITH ERROR STATUS 0` ends with 0 and
`STOP RUN WITH NORMAL STATUS 7` ends with 7. A main program's `GOBACK` takes the same phrases in COBOL 2023
(`GOBACK WITH NORMAL STATUS 4` ends with 4). The status is an integer; an alphanumeric operand is read as the digits it holds (`STATUS "007"` is 7, `STATUS "ABEND"` is 0), a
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

## A program called from a .NET host

A .NET program that calls a COBOL program begins its run unit with `RunUnit.Run`, and the COBOL program ends it
without ending the host. In a host, a `STOP RUN`, and a fatal condition that terminates the run unit, end the run unit
only. The compiler's runtime performs the section 14.6.11 actions (every file of the run unit is closed), starts a new
run unit as the host's current one, and throws one documented, catchable exception,
`WiseOwl.Cobol.Runtime.RunUnitEndedException`. Its `ExitStatus` is the `STOP RUN` status, or 1 for an abnormal
termination, and its `Abnormal` property says which kind of ending it was. The runtime never calls `Environment.Exit`,
and no other exception type reaches the host for a run-unit ending. This is the determination for Annex A.1 item 167
in the conformance statement. Section 14.9.42.4 general rule 6 says that "control is transferred to the operating
system" when the run unit terminates, and for a COBOL program called from .NET the host is that system's counterpart.

Given this COBOL program, which counts its activations in WORKING-STORAGE and ends the run unit on the second:

```cobol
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

```csharp
using System;
using WiseOwl.Cobol.Runtime;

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

```text
call number 1
call number 2
run unit ended: status 7, abnormal False
call number 1
host continues
```

The host's `Cobol.stopper.STOPPER.Call` is the generated host entry; see [.NET interoperability](../../dotnet-interop/)
for it and for how to build such a host. A call made outside `RunUnit.Run` joins the run unit current for the host's
execution context, and that run unit ends at process exit.
