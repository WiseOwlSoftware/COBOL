---
title: Migrating from IBM, Micro Focus and GnuCOBOL
description: What carries over from IBM Enterprise COBOL, Micro Focus and GnuCOBOL programs, what is a dialect extension Wise Owl COBOL accepts or refuses, and how Wise Owl COBOL relates to other COBOL implementations.
sidebar:
  order: 7
---

Wise Owl COBOL implements the standard. It accepts what the chosen ISO edition defines, a documented list of vendor
extensions, and source that breaks a rule of the standard where its meaning is clear, with a warning. It refuses the rest by name. For programs
[written for GnuCOBOL](#programs-written-for-gnucobol) there are two options more. There is no IBM or Micro Focus mode. A program
written for another compiler therefore moves in three kinds of steps: switch on the options that match the source's
era and data, replace what is refused, and check the data the program shares with its old environment.

## Compile in migration mode first

```bash
cobol program.cob --std 85 --flag-extensions
```

- `--std` names the edition the program was written for. Programs from the 1980s and 1990s usually need `--std 85`,
  because later editions removed constructs such as `ALTER` and `STOP "literal"`. If you would rather build under the
  current edition while you replace the removed constructs, add `--permissive`; each removed construct then becomes a
  warning that names it. Removed elements without effect on the program, such as `AUTHOR` and `LABEL RECORDS`, are warnings with no option (see
  [Editions](../user-guide/editions/#a-construct-the-edition-removed)).
- `--flag-extensions` warns (COBOL2894) at each vendor extension the compiler accepts, and names the standard form to
  write instead. The list of warnings is your list of nonstandard constructs. The register is section 3.2 of the
  conformance statement (clause 4.2.10).
- `--sign-encoding` decides how a signed DISPLAY number stores its sign: `ibm` (the default) is what IBM Enterprise
  COBOL, Micro Focus and GnuCOBOL's `-fsign=ebcdic` write, and `ascii` is what GnuCOBOL writes by default on a PC (Annex
  A.1 item 177). Choose the one that matches the data files the program reads. Under `--compat gnucobol` the default is `ascii`.
- Source written with the free-form layout common in Micro Focus and GnuCOBOL code needs `--source-format free`; see
  [Source format and COPY libraries](../user-guide/source-format/).

## Programs written for GnuCOBOL

GnuCOBOL's default mode does not enforce every rule of the standard. A program that it compiles can therefore draw warnings and errors here about
spaces, periods or file entries that never troubled you. Compile it with `--compat gnucobol`:

```bash
cobol program.cob --compat gnucobol
```

In a project file the property is `<CobolCompat>gnucobol</CobolCompat>`. The option does two things: it accepts the forms of both tables below, and it stores
the sign of a number as GnuCOBOL does. If the program reads no data file with signed DISPLAY numbers, `--permissive` accepts the same source.

Each place that breaks a rule draws a warning that names the rule and says what the program does, so the warnings are the list of what to change.

**Accepted without an option.** The meaning of these forms is clear. `--strict` makes errors of them.

| Accepted | What the program does |
|---|---|
| `DISPLAY"A"N` | The literal and the word beside it are read as if a space stood between them |
| `COMPUTE N = A+B`, `IF A=B` | The operator is read as if a space stood on each side of it |
| `ADD A,B TO C`, `ADD 1,2 TO C` | The comma or semicolon separates the operands |
| `DISPLAY A.DISPLAY B.` | The period ends the sentence |
| two periods, or a period alone | The period is ignored |
| `LABEL RECORD ARE STANDARD` | The clause has no effect, as LABEL RECORDS ARE has none |
| `PROGRAM-ID. "MY-PROG".` | The characters of the literal are the name of the program, and CALL finds the program by them |
| `PROGRAM-ID. TEST.` | The word is the name of the program, and stays reserved everywhere else |
| a data item or paragraph named like its program | The word names the program in PROGRAM-ID and END PROGRAM and the other thing everywhere else |
| `ALTERNATE KEY IS K` | It is the ALTERNATE RECORD KEY clause |
| `FILE STATUS` with a `PIC 99` item | The two digits of the I-O status are stored in it |
| `CALL "P" USING 5 "text"` | The number is converted to the parameter, and any other literal is passed as its characters. What the called program stores in it is lost |
| `CALL "P" USING BY VALUE N` | The value is converted to the parameter, which the called program must describe with BY VALUE |
| `CALL "P" USING FUNCTION TRIM(A)` | The value of the function is passed in storage of its own, and what the called program stores in it is lost |
| `DISPLAY IX`, `MOVE IX TO N` | The operand is the occurrence number the index holds, a signed integer of nine digits |
| `OCCURS 5 DEPENDING ON N` | The table has as many elements as the item says, up to the number written |
| `01 T PIC 9 OCCURS 5.` | The entry describes a table, as an entry of level 02 does |
| `PIC 9(38)`, an item or literal of 32 to 38 digits, from COBOL-2002 | Every digit is kept and native arithmetic is exact. `ARITHMETIC IS STANDARD-DECIMAL` keeps 34 digits and `STANDARD` 32 (31 where the result is stored without ROUNDED), with the warning COBOL3150, and a function such as SQRT or MEAN gives 34 digits at most |
| `05 P USAGE POINTER` in a group | The group holds the pointer: a MOVE of the group copies it, and a MOVE of LOW-VALUES to the group makes it NULL |
| paragraphs before the first section | They are executed in the order written, before the sections, and PERFORM and GO TO reach the paragraphs |
| `STRING A DELIMITED BY SIZE INTO B(3:4)` | The characters go into that part of the item alone |

**Accepted with `--permissive` or `--compat gnucobol`.** These forms have a meaning, but they can hide a mistake, so without the option they are errors. Look at each
place: the program may do something else than its author meant.

| Accepted | What the program does |
|---|---|
| a statement after `GO TO` or `STOP RUN` | The statements after it are never executed |
| `EXIT` among other statements | EXIT does nothing and control goes on with the next statement; it does not leave the paragraph |
| `NEXT SENTENCE` in an `IF` with `END-IF` | Control goes past the next period, not to the statement after END-IF, and leaves every loop it stands in |
| an `IF` with no `END-IF` inside an inline `PERFORM` | The statement ends where the phrase or the statement that holds it ends |
| an inline `PERFORM` with no statement in it | The loop runs: the operands of VARYING change and the condition is tested. Nothing else is done in it |
| `PIC X(3) VALUE "ABCDE"` | The characters beyond the size of the item are left out |
| `STRING` of a `PIC 9(3)V99` item | Its digits are sent and no decimal point |
| a numeric or edited RECORD KEY | The records are ordered by the bytes of the key as it is stored. Keys of zero and above are in the order of their values, and negative keys are not. A key described with S and without SIGN SEPARATE needs `--compat gnucobol` (or `--sign-encoding ascii`) for that order |
| a record larger than its RECORD CONTAINS clause | The records of the file have the size of the largest record description |

Section 3.14 of the conformance statement has the whole list, with the rule and the standard form for each. Three things to know:

- **A program that keeps the rules means the same** under every option. `--compat gnucobol` changes one default: how the sign of a signed DISPLAY number is
  stored (see below).
- **What later editions removed.** GnuCOBOL still has `LABEL RECORDS`, `AUTHOR` and other elements without effect on the program. They compile with a
  warning and need no option. Both options also accept the removed elements that do something, such as `ALTER`.
- **Elements newer than `--std` stay refused.** GnuCOBOL mixes the editions. Compile with the default edition, COBOL 2023, unless you have a reason not to.

This program breaks four rules whose meaning is clear. It compiles with warnings:

```cobol title="miggnu.cob" edition=2023 format=fixed expect=COBOL0901,COBOL2404,COBOL2633,COBOL2993
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9 OCCURS 3 VALUE 2.
       01 N PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = T(1)+T(2).
           DISPLAY"N IS "N.
           STOP RUN.
```

```text title="Output"
N IS 004
```

**Some forms are errors under every option,** because no reader could rely on a meaning: a literal with no closing quotation mark, a missing period that changes which statements belong
together, an expression as an argument of `CALL "P" USING`, a table of level 01 as a parameter or as the record of a file, and one word for a data
item and a condition-name.

**Check the data too.** GnuCOBOL on a PC stores the sign of a signed DISPLAY number as `--sign-encoding ascii` does, so `--compat gnucobol` makes `ascii`
the default, and a sequential file goes from one compiler's program to the other's unchanged. An explicit `--sign-encoding ibm` wins. Two things follow:

- Programs that call each other must store signs alike. A program compiled with `--compat gnucobol` and one compiled without it that both have signed DISPLAY items
  do not run together: the CALL fails and says why. Give both the same `--sign-encoding`.
- So must programs that share a data file, and there nothing checks it: a number whose sign was stored the other way is not numeric.

GnuCOBOL's indexed files have a format of their own: write such a file out as a sequential file with the old program and load it with the new one.

## What carries over

| Construct | Status in Wise Owl COBOL |
|---|---|
| `USAGE COMP-3`, `COMPUTATIONAL-3` | accepted extension; the standard form is `PACKED-DECIMAL`. |
| `USAGE COMP-1`, `COMP-2` | accepted extensions; the standard forms are `FLOAT-SHORT` and `FLOAT-LONG`. |
| `USAGE COMP`, `COMP-4`, `COMP-5` | `COMP` is the standard abbreviation of `BINARY`; `COMP-4` and `COMP-5` are accepted extensions (standard forms: `BINARY`, and the fixed-width `BINARY-CHAR`, `BINARY-SHORT`, `BINARY-LONG`, `BINARY-DOUBLE`). |
| `GOBACK RETURNING value`, `EXIT PROGRAM RETURNING value` | accepted extensions (GnuCOBOL, Micro Focus), for a literal or an item. The value goes to the PROCEDURE DIVISION RETURNING item; in a program with no such item it is the value of `RETURN-CODE`: the exit status of a main program, and what the caller of a called program finds there. A written `WITH ... STATUS` phrase of a GOBACK wins over it. |
| `SET program-pointer TO ENTRY` | accepted extension (IBM, Micro Focus). |
| `RECORDING MODE` | accepted extension; `F` keeps records of one length, `V` and `S` keep the length of each record. |
| `BLOCK CONTAINS 0` | accepted extension; no file has blocks. |
| `78 name VALUE value` | accepted extension; expressions go from left to right as in Micro Focus and GnuCOBOL. The standard form is `01 name CONSTANT AS value` (COBOL 2002). |
| `ID DIVISION` | accepted extension. |
| `ASSIGN TO DYNAMIC name`, `ASSIGN TO EXTERNAL name` | accepted extensions; the standard forms are `ASSIGN USING name` (COBOL 2002) and `ASSIGN TO name`. |
| `ACCEPT OMITTED` | accepted extension: waits for the Enter key. |
| `EJECT`, `SKIP1`, `SKIP2`, `SKIP3` and `TITLE` lines | accepted extensions; they [act on the listing](../user-guide/listing/#eject-skip-and-title-lines). |
| `CBL`, `PROCESS` and `$SET` lines | accepted, `$SET SOURCEFORMAT` acts, and the other options are ignored with one warning that names them ([COBOL9842](../reference/diagnostics/cobol9842/)). |
| Signed DISPLAY numbers | both conventions, chosen with `--sign-encoding`. |
| Binary items | two's complement, most significant byte first, in 1 byte for 1 to 2 digits, 2 for 3 to 4, 4 for 5 to 9, 8 for 10 to 18 and 16 for 19 to 31 (Annex A.1 item 205). |
| COPY libraries | supported; see the search order in [Source format and COPY libraries](../user-guide/source-format/). |

**A value that does not fit a binary item.** A MOVE to a `COMP-5`, `BINARY-CHAR`, `BINARY-SHORT`, `BINARY-LONG` or `BINARY-DOUBLE` item
keeps the low-order bits of the value, as GnuCOBOL, IBM Enterprise COBOL and Micro Focus do for `COMP-5`. The sign can change: `MOVE 40000` to a `BINARY-SHORT` item
stores -25536. A `COMP`, `COMP-4` or `BINARY` item keeps the low-order decimal digits of its PICTURE: `MOVE 12345` to `PIC S9(4) COMP` stores 2345.
Neither raises an exception condition. To detect such a value, write `COMPUTE item = value ON SIZE ERROR ...`; the item is then unchanged.

Check three layout differences in records that are written to files or passed to other programs. A binary item of 1 or
2 digits takes one byte, where IBM Enterprise COBOL stores 1 to 4 digits in two bytes: `PIC S9(2) COMP` is 1 byte and
`PIC S9(4) COMP` is 2. A `SYNCHRONIZED` binary item adds no padding (Annex A.1 item 205): in `01 REC.  05 A PIC X.
05 B PIC S9(9) COMP SYNC.` the record is 5 bytes, where a compiler that aligns would make it 8. And a `HIGH-VALUE` byte read back from a fixed-record file is the
character U+FFFF, which also stands for a real `ÿ` that passed through a byte (Annex A.1 item 31).

## What is refused, and what to write instead

Each of these is an error with a code of its own. None is a construct an edition removed, so `--permissive` does not
change them.

| Source construct | Diagnostic | What to do |
|---|---|---|
| `ENTRY "name"` secondary entry points | COBOL2269 | make the entry point a separate program, or a nested program, and CALL it |
| `JSON GENERATE`, `JSON PARSE`, `XML GENERATE`, `XML PARSE` | COBOL0313 | not supported; generate or parse the text in a .NET host that calls the program |
| `EXEC SQL`, `EXEC CICS` and other embedded-language blocks | COBOL5818, once per block, at its `EXEC` | run the vendor's precompiler first and compile the COBOL it writes; the compiler has no precompiler; a block with no `END-EXEC` before the period that ends its sentence is COBOL5842 instead, once, at its `EXEC`. `EXEC` and `END-EXEC` are not reserved words, so a data item may still be named so, and a program that names one is read as COBOL throughout |

For example, this program is refused:

```cobol title="migentry.cob" edition=2023 format=fixed expect=COBOL2269
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIGENTRY.
       PROCEDURE DIVISION.
           DISPLAY "main entry"
           GOBACK.
           ENTRY "OTHER"
           DISPLAY "other entry"
           GOBACK.
```

```text title="Compiler output"
  migentry.cob(6,12): error COBOL2269: ENTRY: ISO/IEC 1989 defines no ENTRY statement — a secondary entry point is a vendor extension, and this implementation admits none (ISO §2023:4.2.2). Make the entry point a separate program, or a nested program, and CALL it ...
```

## Vendor features the compiler accepts

These compile at every `--std` and do what the compiler they come from does. `--flag-extensions` names each use and its
standard form. [Editions](../user-guide/editions/#nonstandard-extensions) lists them all.

| Source construct | Standard form | From edition |
|---|---|---|
| `MOVE 4 TO RETURN-CODE`, `STOP RUN 4`, `STOP RUN RETURNING 4` | `STOP RUN WITH NORMAL STATUS 4`, or `WITH ERROR STATUS 4` | 2002 |
| `LENGTH OF X` | `FUNCTION BYTE-LENGTH(X)` for bytes, `FUNCTION LENGTH(X)` for character positions | 2002; `LENGTH` in 85 |
| `DISPLAY X UPON SYSERR`, `ACCEPT X FROM SYSIN` | the same with a mnemonic-name that SPECIAL-NAMES declares | 85 |
| `ACCEPT X FROM ENVIRONMENT "HOME"`, `ACCEPT X FROM COMMAND-LINE`, `SET ENVIRONMENT "HOME" TO X` | none | |
| `DISPLAY "NAME" AT 0510`, `ACCEPT X LINE 5 COLUMN 10` | a screen item of the SCREEN SECTION | 2002 |
| `PERFORM FOREVER` | `PERFORM UNTIL EXIT` | 2023 |
| `CALL STATIC "P"`, `CALL "P" GIVING X` | `CALL "P"`, `CALL "P" RETURNING X` | 85; `RETURNING` in 2002 |
| `IF A EQUALS B` | `IF A EQUAL TO B` | 85 |
| `INSPECT X TALLYING N FOR TRAILING SPACES` | `INSPECT BACKWARD X TALLYING N FOR LEADING SPACES` | 2023 |
| `SORT-RETURN` | the FILE STATUS items of the files | 85 |
| `ORGANISATION IS INDEXED`, `INITIALISE X`, `SYNCHRONISED` | the same with a Z: `ORGANIZATION`, `INITIALIZE`, `SYNCHRONIZED` | 85 |
| `FUNCTION CONCATENATE (A B)` | `FUNCTION CONCAT (A B)` | 2023 |
| `FUNCTION SUBSTITUTE-CASE (A "x" "y")` | `FUNCTION SUBSTITUTE (A ANYCASE "x" "y")` | 2023 |
| `FUNCTION STORED-CHAR-LENGTH (A)` | `FUNCTION LENGTH (FUNCTION TRIM (A TRAILING))`, which gives 1 for an item that is all spaces | 2014 |
| `FUNCTION HEX-OF (A)`, `FUNCTION HEX-TO-CHAR (A)` | `FUNCTION CONVERT (A ANY ANUM HEX)`, `FUNCTION CONVERT (A HEX ANUM)` | 2023 |
| `FUNCTION MODULE-ID` | `FUNCTION MODULE-NAME (CURRENT)`, in a contained program `(NESTED)` | 2023 |
| `FUNCTION MODULE-DATE`, `FUNCTION MODULE-TIME` | `FUNCTION WHEN-COMPILED (1:8)`, `FUNCTION WHEN-COMPILED (9:6)` | 85 |
| `PIC X COMP-X`, `PIC XX COMP-X` | `BINARY-CHAR UNSIGNED`, `BINARY-SHORT UNSIGNED`, with no PICTURE | 2002 |
| `SIGNED-INT`, `UNSIGNED-INT`, `BINARY-INT` | `BINARY-LONG SIGNED`, `BINARY-LONG UNSIGNED`, `BINARY-LONG` | 2002 |
| `PROCEDURE-POINTER` | `PROGRAM-POINTER` | 2002 |
| `TALLY` as a special register | declare it: `01 TALLY PIC 9(5) BINARY VALUE 0.` | 85 |

Write such a usage, or `SYNCHRONISED`, before the OCCURS clause of its entry. In `OCCURS 3 INDEXED BY IX COMP-X` the word is a
second index-name, as the standard has it, and the compiler warns if nothing refers to that index
([COBOL9853](../reference/diagnostics/cobol9853/)).

## Vendor words that have a standard form

These are common in programs for other compilers. Each is an error here, because the standard does not define it. Most of the
standard forms are newer than COBOL 1985: compile such a program at the edition in the last column or a later one.

| Source construct | Standard form | From edition |
|---|---|---|
| `COMP-6` | `PACKED-DECIMAL WITH NO SIGN` | 2023 |
| `PIC X(3) COMP-X`, and the other sizes that are not 1, 2, 4 or 8 bytes | `PIC X(3)`, and compute the value of the bytes | 85 |
| `PIC G(3) DISPLAY-1` | `PIC N(3) USAGE NATIONAL` | 2002 |
| `Z"abc"` | `"abc" & X"00"` | 2002 |
| `WHEN-COMPILED` as a special register | `FUNCTION WHEN-COMPILED` | 85 |
| `EXHIBIT NAMED X`, `TRANSFORM X FROM "a" TO "b"` | `DISPLAY "X = " X`, `INSPECT X CONVERTING "a" TO "b"` | 85 |
| `ACCEPT ... FROM COMMAND-LINE`, `ACCEPT ... FROM ENVIRONMENT` | none: a [.NET host](../dotnet-interop/) passes the values as arguments | |

A `CALL` of a library routine that another compiler supplies, such as `CALL "SYSTEM"` or `CALL "CBL_DELETE_FILE"`, compiles, because the
compiler cannot know which programs are there when it runs. If none is, the `ON EXCEPTION` phrase runs, or the run unit ends with a
message that names the program. Write the routine as a COBOL program of that name, or do its work in the .NET host.

Sections 4 and 5 of the conformance statement list every optional facility that Wise Owl COBOL does not claim, with the
diagnostic for each. A construct that is neither accepted nor listed there is either not standard
COBOL or a defect; report it.

## Interaction between COBOL implementations (clause 4.2.4)

ISO/IEC 1989:2023 clause 4.2.4 says that when an implementation supports the transfer of control and the sharing of
external items between runtime elements translated by different COBOL implementations, its documentation names the
implementations supported.

**Wise Owl COBOL supports no such interaction.** A CALL resolves only Wise Owl COBOL programs, so control never passes to or
from a runtime element another COBOL implementation translated, and a program shares EXTERNAL items only with other
Wise Owl COBOL programs of the same run unit (Annex A.1 items 13, 15 and 141; see [.NET interoperability](../dotnet-interop/)).
A COBOL program compiled for .NET by another vendor is, to Wise Owl COBOL, a non-COBOL module.

What can move between Wise Owl COBOL and another implementation is data, and the representation choices above exist for
that. Files and records laid out by the declarations the two programs share (the data description entries, the
`--sign-encoding` convention, the binary layout above, the character encoding in [Files and I-O](../user-guide/files/))
are the interface. To keep two programs that must exchange control in step, migrate them together and compile them
into one Wise Owl COBOL run unit.
