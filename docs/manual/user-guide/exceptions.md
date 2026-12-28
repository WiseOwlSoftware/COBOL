---
title: Exceptions and checking
description: How to turn exception checking on, handle an exception condition with a declarative, and what happens to a fatal condition nobody handles.
sidebar:
  order: 6
---

An exception condition is a run-time event the standard names, such as a subscript outside its table or a numeric
field that holds characters that are not digits. Each has an exception-name that starts `EC-`, for example
`EC-BOUND-SUBSCRIPT`. The [exception conditions](../../reference/exception-conditions/) reference lists them all.

## Checking is off until you turn it on

An exception status indicator is set only when checking for the condition is enabled, either by a TURN compiler directive
or by a WHEN phrase in a PERFORM statement (ISO/IEC 1989:2023 section 14.6.13.1.1). The compiler turns nothing on by
default, so a program that does not ask for checking is not checked. The standard then leaves the effect of a fatal
condition to the implementor. Wise Owl COBOL goes on where there is something to go on with: a subscript outside its table
reads an empty item, and a store to it is lost. Where there is nothing, the run unit ends with status 1 although checking
is off: a division by zero with no ON SIZE ERROR phrase (COBOL 2002 and later), or a CALL with no ON EXCEPTION phrase of a
program that is not found. The entry D-FATAL-UNCHECKED in section 3 of the conformance statement gives the outcome of
every condition.

The TURN directive (section 7.3.25) enables checking from where it is written. This program checks subscripts:

```cobol title="exc.cob" edition=2023 format=fixed exit=1
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ITEM PIC 9 OCCURS 3 TIMES VALUE 7.
       01 I PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY ITEM(I)
           DISPLAY "after"
           STOP RUN.
```

With the directive, the subscript 5 raises `EC-BOUND-SUBSCRIPT` and the run unit ends abnormally; without the line,
checking is off and the program carries on unchecked. Because a fatal exception condition that nothing handles ends the
run unit abnormally (section 14.6.13.1.3, rules 4 to 7), the checked program prints this on the standard error stream
and exits with status 1:

```text title="Standard error"
abnormal run-unit termination: EC-BOUND-SUBSCRIPT (fatal): subscript 5 is outside 1..3 (ISO §2023:8.4.2.3.4 GR2)
   at exc.cob(10,12) in program EXC
```

The second line names the statement: its source file, line and column, and the program that holds it. The [run units](../run-units/#where-the-run-unit-ended)
chapter describes these lines.

## Handle a condition with a declarative

A `USE AFTER EXCEPTION CONDITION` declarative runs when its condition is raised and checking for it is enabled.
`FUNCTION EXCEPTION-STATUS` names the condition that caused it. In a procedure division with declaratives every statement is in a
section, so the program's own statements now start with a section header:

```cobol title="handle.cob" edition=2023 format=fixed
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HANDLE-IT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ITEM PIC 9 OCCURS 3 TIMES VALUE 7.
       01 I PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HANDLE SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "caught " FUNCTION EXCEPTION-STATUS
           RESUME NEXT STATEMENT
           .
       END DECLARATIVES.
       MAIN SECTION.
           DISPLAY ITEM(I)
           DISPLAY "after"
           STOP RUN.
```

```text title="Output"
caught EC-BOUND-SUBSCRIPT
after
```

`RESUME NEXT STATEMENT` abandons the statement that raised the condition and continues after it, so the program prints `after`
and the run unit ends normally. The standard notes that this might not be advisable for most fatal conditions. Without the
RESUME statement the declarative ends normally, and for a fatal condition the abnormal termination follows (section 14.6.13.1.3,
rule 5): the program prints `caught EC-BOUND-SUBSCRIPT` and ends with status 1. RESUME is the optional module of Annex A.4.12, which Wise Owl COBOL claims.

## Test the content of an item in an EVALUATE

With checking for `EC-DATA-INCOMPATIBLE` on, a class condition is the safe way to ask whether an item holds valid content:
it raises nothing, whatever the item holds (section 14.6.13.2). In an EVALUATE statement the protection depends on how the
other WHEN phrases are written. Take `W`, a numeric item that holds the characters `12A`:

```cobol title="evalw.cob" edition=2023 format=fixed
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC X(3) VALUE "12A".
       01 W REDEFINES WX PIC 9(3).
       PROCEDURE DIVISION.
           EVALUATE W
             WHEN NOT NUMERIC DISPLAY "not numeric"
             WHEN = 5 DISPLAY "five"
           END-EVALUATE
           STOP RUN.
```

It prints:

```text title="Output"
not numeric
```

Write `WHEN 5` in place of `WHEN = 5` and the statement raises
`EC-DATA-INCOMPATIBLE` before it looks at any WHEN phrase:

| Written | With `W` not numeric |
|---|---|
| `WHEN NOT NUMERIC` … `WHEN = 5` | prints `not numeric` |
| `WHEN NOT NUMERIC` … `WHEN 5` | raises the condition |
| `IF W NOT NUMERIC` … `ELSE EVALUATE W WHEN 5` … | the IF decides, and the EVALUATE is not executed |

The reason is in the standard. An object that starts with a relational operator, a class or a sign, such as `= 5` or
`NOT NUMERIC`, makes the pair a condition of its own (section 14.9.13.3, rule 8), so the item is referred to when that
condition is evaluated. For any other object, such as `5`, `A-FIELD` or `1 THRU 9`, the statement assigns the subject its
value at the beginning (section 14.9.13.4, rule 3), and one such object is enough. The same holds for a boolean item and
`BOOLEAN`, and for part of an item, such as `W-FLAGS(2:2)`. The conformance statement's entry
D-EVALUATE-SUBJECT-REFERENCE gives the whole rule.

## Exceptions and a .NET host

A program called from a .NET host that raises an exception condition no declarative handles ends its run unit, and the
host receives a `RunUnitEndedException` with `Abnormal` true; see [Run units and STOP RUN](../run-units/). A condition
that propagates out of a program the host called, or a program that cannot be activated, reaches the host as a
`CobolCallException` whose `EcName` is the exception-name; see [.NET interoperability](../../dotnet-interop/).

## I-O status and the conditional phrases

File status values and the AT END and INVALID KEY phrases are part of file handling (ISO section 9.1.13), not of the
TURN directive. The status values a statement can produce, and the ones Wise Owl COBOL defines where the standard leaves
the value to the implementor, are in the conformance statement's section 7 (Annex A.1 items 107, 129 and the rows around
them).
