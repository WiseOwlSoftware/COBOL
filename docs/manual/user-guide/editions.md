---
title: Editions, --permissive, --strict and extensions
description: How --std selects COBOL 1985, 2002, 2014 or 2023, what the compiler does with a construct the edition lacks or removed, and which source outside the standard it accepts.
sidebar:
  order: 2
---

Wise Owl COBOL is four compilers in one command. `--std` names the edition of ISO/IEC 1989 the compilation group is
written for, and the compiler accepts what that edition defines. It also accepts some source that no edition defines, and says so with a warning:
[Source outside the standard](#source-outside-the-standard) says what, and how to have it refused.

| `--std` | Edition |
|---|---|
| `85` | ISO/IEC 1989:1985 |
| `2002` | ISO/IEC 1989:2002 |
| `2014` | ISO/IEC 1989:2014 |
| `2023` | ISO/IEC 1989:2023, the default |

## Which edition to choose

- **A new program:** 2023, the default. You need no option.
- **A program written for another COBOL compiler:** usually `85`, with the additions that [Migrating](../../migrating/) lists. If it uses
  free-form source or user-defined functions, use `2002` or later.
- **A program that has to compile with another vendor's standard mode:** the edition of that mode, so that the compiler refuses what
  the other one does not have.

Programs of different editions can call each other in one run unit; see
[Units compiled at different editions](../../separately-compiled-units/#units-compiled-at-different-editions).

## A construct the edition does not have yet

A construct introduced by a later edition is an error, naming the edition that introduced it. `EXIT PERFORM` came in
with COBOL 2002, so `cobol loop.cob --std 85` refuses this program:

```cobol title="loop.cob" edition=85 format=fixed expect=COBOL0900
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
               IF I = 5
                   EXIT PERFORM
               END-IF
               DISPLAY I
           END-PERFORM
           STOP RUN.
```

```text title="Compiler output"
  loop.cob(10,20): error COBOL0900: the EXIT PERFORM statement requires COBOL-2002 (targeting COBOL-85) — ...
```

The same source compiles with `--std 2002` and later. `--permissive` does not change this: it never accepts a
construct from a later edition.

## A construct the edition removed

Some elements that a later edition deleted have no effect on the program: they are comments, or they describe tapes, labels and memory that
no longer matter. The program compiles, and each place draws a warning. They are:

- the `AUTHOR`, `INSTALLATION`, `DATE-WRITTEN`, `DATE-COMPILED`, `SECURITY` and `REMARKS` paragraphs;
- the `MEMORY SIZE` and `SEGMENT-LIMIT` clauses of the OBJECT-COMPUTER paragraph;
- the `LABEL RECORDS`, `VALUE OF` and `DATA RECORDS` clauses of a file description, `PADDING CHARACTER` and `MULTIPLE FILE TAPE`;
- the `>>FLAG-85` and `>>FLAG-NATIVE-ARITHMETIC` directives, which only ask for warnings.

With `--strict` each is an error.

Any other construct that a later edition deleted is an error at the editions that lack it, and the message names the
edition that removed it. Most removals draw COBOL0902, and a few have a code of their own. `ALTER` is in COBOL 85 and
was removed by COBOL 2002:

| `--std` | Result for a program that uses `ALTER` |
|---|---|
| `85` | compiles, with the warning `COBOL0903`: the statement is obsolete in COBOL-85 |
| `2002`, `2014`, `2023` | `error COBOL0810: the ALTER statement was removed in COBOL-2002` |

With `--permissive` such a construct compiles at every edition and the error becomes a warning with the same
code (`STOP "pause"`, removed by COBOL 2002, is COBOL0902 as an error and as a warning). `--permissive` is the
migration mode: it lets a program that uses deleted constructs build under a current edition while you replace them, and the warnings are the list of what is left to replace. It works with any `--std`.

`--permissive` also accepts some source that breaks a rule of every edition, as the next section says.

## Source outside the standard

Three options decide what happens to source that the edition does not have:

| Option | A broken rule, the meaning clear | A broken rule that can hide a mistake | A [vendor extension](#nonstandard-extensions) | A removed construct without effect | Any other removed construct |
|---|---|---|---|---|---|
| none | warning | error | accepted; a warning with `--flag-extensions` | warning | error |
| `--permissive` | warning | warning | the same | warning | warning |
| `--compat gnucobol` | warning | warning | the same | warning | warning |
| `--strict` | error | error | error | error | error |

A program of the standard means the same under each of them and compiles under `--strict`.

- **The meaning is clear** when a reader has one reading of the source and the program does exactly that: `DISPLAY"A"N` with no space, `COMPUTE N = A+B`,
  `LABEL RECORD ARE STANDARD`. The program compiles, and each place draws a warning that names the rule and says what the program does.
- **The source can hide a mistake** when it has a meaning, and the programmer may have meant something else: a statement after `GO TO`, a VALUE
  literal longer than its item, `EXIT` among other statements, a loop with nothing in it. It is an error, because the program would run and might be wrong. With `--permissive` it is a
  warning.
- **`--compat gnucobol`** is `--permissive` with `ascii` as the default of `--sign-encoding`, for programs whose data files GnuCOBOL wrote. It is an option of its own because
  it changes how data is stored. See [Programs written for GnuCOBOL](../../migrating/#programs-written-for-gnucobol).
- **`--strict`** makes an error of every use of something the standard does not have. Use it for source that has to compile with other
  compilers. It cannot be combined with `--permissive` or `--compat`.

[Migrating](../../migrating/#programs-written-for-gnucobol) lists the forms of both classes, and section 3.14 of the conformance statement has the whole list with
the rule and the standard form for each. Clause 4.2.2 of COBOL 2023 asks a compiler for a warning mechanism that indicates violations of the
general formats and the syntax rules; it does not ask it to refuse the program. Every other violation is an error.

This program has no space before a literal. It compiles, displays `Total: 7` and draws a warning; with `--strict` it is refused with the same code.

```cobol title="total7.cob" edition=2023 format=fixed expect=COBOL2633
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOTAL7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY"Total: " N
           STOP RUN.
```

```text title="Output"
Total: 7
```

## A paragraph whose clause order changed

Every edition requires the clauses of a general format in the order the format prints them, unless a rule of that
format says otherwise, and the SPECIAL-NAMES paragraph has no such rule. The editions print its clauses in different
orders:

| `--std` | Order of the SPECIAL-NAMES clauses |
|---|---|
| `85` | switch entries (implementor-name `IS` ...), `ALPHABET`, `SYMBOLIC CHARACTERS`, `CLASS`, `CURRENCY SIGN`, `DECIMAL-POINT` |
| `2002` | switch entries, `ALPHABET`, `SYMBOLIC CHARACTERS`, `LOCALE`, `ORDER TABLE`, `CLASS`, `CURRENCY SIGN`, `DECIMAL-POINT`, `CURSOR`, `CRT STATUS` |
| `2014`, `2023` | `ALPHABET`, `CLASS`, `CRT STATUS`, `CURRENCY SIGN`, `CURSOR`, `DECIMAL-POINT`, dynamic-length structures, `LOCALE`, switch entries, `SYMBOLIC CHARACTERS`, `ORDER TABLE` |

A clause written after one the edition prints later draws warning COBOL2987, once for each misplaced clause, and the clause means what it means in its
place. With `--strict` it is an error. A COBOL-85
program that writes a switch entry before `ALPHABET`, `CLASS` or `CURRENCY SIGN` therefore compiles without a warning at `--std 85`
and `--std 2002` and with one at `--std 2014` and `--std 2023`:

```cobol title="names.cob" edition=2023 format=fixed expect=COBOL2987
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NAMES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS PRICES-ON
           CURRENCY SIGN IS "<".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STOP RUN.
```

```text title="Compiler output"
  names.cob(7,12): warning COBOL2987: SPECIAL-NAMES paragraph: 'CURRENCY SIGN IS "<"' is written after 'SWITCH-1 IS PRICES-ON', but ISO §2023:12.3.7.2's general format prints it before — ...
```

To be rid of the warning, compile the program
with the `--std` it was written for, or move the clauses into the order of the edition you compile it under. 2002 puts
`SYMBOLIC CHARACTERS` before `CLASS` and 2014 and 2023 put it after, so a paragraph that has both is in order at one of
those editions only.

## An archaic or obsolete construct

Each edition lists its archaic and obsolete elements: ISO/IEC 1989:2023 in Annex F.1 and F.2 (clauses 4.2.12 and 4.2.13),
COBOL 2014 in its Annex F, COBOL 2002 in its Annex G, and COBOL-85 its obsolete elements in Appendix C (the next section).
They should not be used in new programs, and an obsolete element will normally be removed from the next edition. The
compiler supports them in the editions that have them, and flags each use with warning COBOL0903, which does not change
the program; the message calls the element archaic or obsolete, as the list of the edition being compiled does. For example,
`NEXT SENTENCE` is archaic from COBOL 2002 (Annex G.1 item 3) on, and `cobol skip.cob --std 2002` says so:

```cobol title="skip.cob" edition=2002 format=fixed expect=COBOL0903
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SKIP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           IF N = 1
               NEXT SENTENCE
           ELSE
               DISPLAY "not one".
           STOP RUN.
```

```text title="Compiler output"
  skip.cob(9,16): warning COBOL0903: the NEXT SENTENCE phrase is archaic as of COBOL-2002 — ...
```

The same use compiles silently with `--std 85`, whose list does not name it. The archaic elements of COBOL 2002 and 2014
are the continuation of a COBOL word across fixed-form lines, the `MOVE` of an alphanumeric figurative constant (`HIGH-VALUE`,
`LOW-VALUE`, `QUOTE`, an `ALL` literal) to a numeric item, `NEXT SENTENCE`, the `ON OVERFLOW` phrase of `CALL`, and an
identifier as a `COPY REPLACING` operand; their obsolete elements are, for 2002, the communication facility, debugging lines
with the `DEBUGGING MODE` clause, and the `PADDING CHARACTER` clause, and for 2014, the `FLAG-85` and
`FLAG-NATIVE-ARITHMETIC` directives, `ARITHMETIC IS STANDARD`, and the `MOVE` of `QUOTE` to a numeric item (archaic at
`--std 2002`, obsolete at `--std 2014`). A construct
that the chosen edition has removed is [treated as the section above says](#a-construct-the-edition-removed).

## The obsolete elements of COBOL-85

ANSI X3.23-1985 requires the documentation to identify the obsolete language elements an implementation has and a
warning mechanism for their use (paragraph 1.5.2.3), and lists them in Appendix C, paragraph 1, items 1 to 18. At
`--std 85` a use of any of them draws warning COBOL0903, which does not change the program: the element compiles and
runs as written. From `--std 2002` each is [a removed construct](#a-construct-the-edition-removed): items 3, 4 and 6 to 9 and SEGMENT-LIMIT compile with a warning, and
the others are errors, or warnings with `--permissive`.

| Item | Obsolete element | Construct row |
|---|---|---|
| 1 | Double character substitution | none: the source character set holds every character of the COBOL character set, so no double character is ever substituted |
| 2 | ALL literal of more than one character with a numeric or numeric-edited item | `all-literal-multichar-numeric-removed-2002` |
| 3 | AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED and SECURITY paragraphs | `identification-comments-removed-2002` |
| 4 | MEMORY SIZE clause | `memory-size-removed-2002` |
| 5 | RERUN clause | `rerun-removed-2002` |
| 6 | MULTIPLE FILE TAPE clause | `multiple-file-tape-removed-2002` |
| 7 | LABEL RECORDS clause | `label-records-removed-2002` |
| 8 | VALUE OF clause | `value-of-removed-2002` |
| 9 | DATA RECORDS clause | `data-records-removed-2002` |
| 10 | ALTER statement | `alter-removed-2002` |
| 11, 12 | KEY phrase of the DISABLE and ENABLE statements | `communication-key-phrase-removed-2002` |
| 13 | ENTER statement | none: the statement is refused at every edition, COBOL7240, because the language-names it connects to are the implementor's and this compiler provides none (paragraph 1.5.2.5.5) |
| 14 | GO TO without a procedure-name | `bare-goto-removed-2002` |
| 15 | REVERSED phrase of OPEN | `open-reversed-removed-2002` |
| 16 | STOP literal | `stop-literal-removed-2002` |
| 17 | The Segmentation module: SEGMENT-LIMIT and a section's segment-number | `segment-limit-removed-2002`, `segment-numbers-removed-2002` |
| 18 | The Debug module: USE FOR DEBUGGING and its debugging sections. Debugging lines and the WITH DEBUGGING MODE clause that compiles them are the Nucleus module's (paragraph VI.7.1), not obsolete at `--std 85` and drawing no warning there; they are obsolete in COBOL 2002 and removed in COBOL 2014 | `use-for-debugging-removed-2002` |

## Nonstandard extensions

Clause 4.2.10 requires the documentation to identify the nonstandard extensions the implementation supports and the
reserved words they add, and requires a warning mechanism for them. The register is section 3.2 of the conformance
statement. The warning mechanism is `--flag-extensions`:

```bash
cobol payroll.cob --flag-extensions
```

With the option, every use of an extension the compiler accepts draws warning COBOL2894, naming the construct, where it
comes from and the standard form to write instead. For example, `USAGE COMP-3` draws a warning that names `USAGE
PACKED-DECIMAL` (ISO section 13.18.60.4). The option is off by default, a compile without it is the same as a compile
that never had the option, and it never changes whether a program compiles or what it does. It works with any `--std` and with
`--permissive`. With `--strict` each such use is an error.

Besides the vendor usages `COMP-1` to `COMP-5`, these features of IBM Enterprise COBOL, Micro Focus and GnuCOBOL are accepted. None reserves a
word: a name a program declares itself is what the name means in it.

| Feature | What it does |
|---|---|
| `RETURN-CODE` | a `PIC S9(9) COMP-5` item, 0 when the run unit starts, that becomes the exit code; after a `CALL` it holds what the called program left there |
| `STOP RUN 4`, `STOP RUN RETURNING item`, `GOBACK RETURNING item` | ends the run unit with that exit code; from a called program, GOBACK leaves the value in the caller's `RETURN-CODE` |
| `EXIT PROGRAM RETURNING item` | returns from a called program and leaves the value in the caller's `RETURN-CODE`; a program that was not called stores it in its own and goes on |
| `LENGTH OF X` | the bytes `X` occupies, wherever an integer may be sent; `CALL "P" USING BY CONTENT LENGTH OF X` passes the number, converted to the parameter |
| `SORT-RETURN` | 0 after a SORT or MERGE that succeeded and 16 after one that failed; 16 stored in an input or output procedure ends the sort |
| `CALL STATIC "P"`, `CALL "P" GIVING X`, `CALL "P" RETURNING OMITTED` | `CALL "P"`; `CALL "P" RETURNING X`; a CALL that drops the called program's value |
| `PERFORM FOREVER` | a loop with no condition, as `PERFORM UNTIL EXIT` of COBOL 2023 |
| `IF A EQUALS B` | `IF A EQUAL TO B` |
| `INSPECT X TALLYING N FOR TRAILING SPACES`, `INSPECT X REPLACING TRAILING ...` | counts or replaces the occurrences at the end |
| `SET ENVIRONMENT "NAME" TO value` | sets an environment variable for this process and the ones it starts |
| `DISPLAY X AT 0510`, `ACCEPT X LINE 5 COLUMN 10 WITH UPDATE` | shows or reads at a position of the screen; see [Screens](../screens/#display-and-accept-at-a-position) |
| `$SET SOURCEFORMAT"FREE"` and other `$SET` lines | the reference format of the lines that follow; the other options are ignored with a warning; see [Source format](../source-format/) |
| `DISPLAY X UPON SYSERR`, `ACCEPT X FROM CONSOLE` | a device-name used without a SPECIAL-NAMES entry |
| `TALLY` | a count of five digits, 0 at the start, that a program and the programs it contains share |
| `ORGANISATION`, `INITIALISE`, `INITIALISED`, `SYNCHRONISED`, `FOREGROUND-COLOUR`, `BACKGROUND-COLOUR` | the standard's words in British spelling |
| `FUNCTION CONCATENATE`, `SUBSTITUTE-CASE`, `STORED-CHAR-LENGTH` | joins its arguments; `SUBSTITUTE` that takes the two cases of a letter as one; the length without trailing spaces, 0 for all spaces |
| `FUNCTION HEX-OF`, `HEX-TO-CHAR` | the hexadecimal digits of the bytes of an item, and the characters of such digits |
| `FUNCTION MODULE-ID`, `MODULE-CALLER-ID`, `MODULE-SOURCE`, `MODULE-DATE`, `MODULE-TIME`, `MODULE-FORMATTED-DATE` | the name of the program, of its caller and of its source file, and when it was compiled |
| `USAGE COMP-X` | with `PIC X`, `X(2)`, `X(4)` or `X(8)`, a binary number without a sign of 1, 2, 4 or 8 bytes; with a numeric PICTURE, `BINARY` |
| `USAGE SIGNED-SHORT`, `UNSIGNED-SHORT`, `SIGNED-INT`, `UNSIGNED-INT`, `SIGNED-LONG`, `UNSIGNED-LONG`, `BINARY-INT`, `BINARY-LONG-LONG`, `BINARY-C-LONG` | binary integers of 2 bytes (short), 4 (int) and 8 (long) |
| `USAGE PROCEDURE-POINTER` | `USAGE PROGRAM-POINTER` |
| `ACCEPT X FROM ENVIRONMENT name`, `ACCEPT X FROM COMMAND-LINE` and the argument and environment devices | reads the environment and the command line; see [Run units](../run-units/#the-environment-and-the-command-line) |

Constructs the compiler recognizes only to refuse them, such as `JSON GENERATE` or `ENTRY`, are errors, not
extensions; see [Migrating](../../migrating/).

## Where each edition's rules come from

Every edition-dependent behavior is derived from the standards themselves. The conformance statement's section 3 records
the choices the standard leaves to the implementor, edition by edition. Each entry of the
[COBOL-85 language reference](../../reference/1985/) shows, under *Editions*, how the 2002, 2014 and 2023 editions
change its rules, and each entry of the [language reference](../../reference/language/) says what is different with `--std 2014` and
`--std 2002`. The [edition matrix](../../reference/editions/) states for each construct the edition that introduced it, the
edition that removed it or made it obsolete, and the diagnostic code.
