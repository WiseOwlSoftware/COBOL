---
title: Source format and COPY libraries
description: Fixed and free reference format, the SOURCE FORMAT directive and --source-format, and how COPY finds library text.
sidebar:
  order: 3
---

## Reference format

A compilation group is written in fixed form or free form. The default is fixed form (ISO/IEC 1989:2023 section
7.3.24.3 general rule 2).

- **Fixed form** keeps the sequence number in columns 1 to 6, the indicator area in column 7, and program text in
  columns 8 to 72. A `*` or `/` in column 7 makes the line a comment, and a `-` continues a literal or word from the
  line before. A `D` (or `d`) in column 7 marks a debugging line, which the editions treat by age: accepted at `--std 85`,
  obsolete (COBOL0903, a warning) at 2002, and removed (COBOL0902, an error) at 2014 and 2023. Any other character in
  column 7 other than a space is an error (COBOL2616).
- **Free form** has no columns: a line is program text from its first character, and comments start with `*>`.

`--source-format` chooses the format the source starts in:

| Value | Meaning |
|---|---|
| `fixed` | fixed form (the default) |
| `free` | free form |
| `auto` | the compiler detects fixed or free form from the lines of the text |

A free-form program compiled in fixed form fails on its first lines, because the first letters of the program fall in
the indicator area:

```text
  freefmt.cob(1,7): error COBOL2616: the indicator area (column 7) holds 'f', which is not a fixed indicator: ...
```

`--source-format free` (or `auto`) compiles it. `--source-format auto` is an implementor choice (Annex A.1 item 158)
and a nonstandard extension (conformance statement section 3.2); state the format with `--source-format` or with the
directive to stay within the standard.

### How `auto` chooses

`auto` counts the lines that only one of the two formats can read:

| Only fixed form can read | Only free form can read |
|---|---|
| a sequence number in columns 1 to 6 | a character in column 7 that is no indicator, as when program text starts in columns 1 to 6 |
| a `*` or `/` comment line with the indicator in column 7 | |
| card tags in columns 73 to 80, on two lines or more | |

The format with more such lines wins, and fixed form wins a tie. A statement that runs past column 72 does not count
against them, because fixed form allows such text and ignores it. It decides only when no line is of either kind: `auto`
then chooses free form, which keeps the statement whole. A text with none of these reads alike in both and is fixed form.
Each copybook is judged by its own lines, so a fixed-form program may copy a free-form copybook; a copybook that reads
alike in both formats takes the format of its `COPY` statement.

No detection is certain. When a source compiled with `auto` is refused, the warning COBOL9850 names the format that was
chosen, the lines it rests on, and the option that states the other one. When a source compiles and `auto` read it as
fixed form, the same warning says how many lines had program text past column 72, which fixed form ignores. State
`--source-format fixed` to keep that reading without the warning, or `--source-format free` to have the text read.

### The SOURCE FORMAT directive

`>>SOURCE FORMAT IS FIXED` and `>>SOURCE FORMAT IS FREE` change the format from that line on, through the next such
directive or the end of the compilation group (section 7.3.24.3 general rule 1). In fixed form a directive is written
in the program-text area, from column 8 (section 7.3.3 syntax rule 3). A directive on the first line may itself be
written in either form (section 7.3.24.3 general rule 4).

## Lines of other compilers

Two kinds of source line that IBM Enterprise COBOL defines are accepted at every edition, as nonstandard extensions
(conformance statement section 3.2). Neither kind reserves a word.

**Lines that control the listing.** A line that holds `EJECT`, `SKIP1`, `SKIP2`, `SKIP3` or `TITLE "text"` and nothing
else, with or without a period, acts on the source listing and has no effect on the program; see
[The source listing](../listing/#eject-skip-and-title-lines). A program that uses one of the words as a name of its own keeps it: a line that
belongs to a statement or an entry is a control line only if the program writes the word nowhere else
and declares no paragraph (in the same Procedure Division) or index-name with it.
`EJECT.` with a period, directly before a statement, is the header of a paragraph and is read so, with a warning
([COBOL9843](../../reference/diagnostics/cobol9843/)): the paragraph before it ends there.

**CBL and PROCESS lines.** Before the IDENTIFICATION DIVISION of a program, a line such as `CBL TRUNC(BIN),LIST` or
`PROCESS APOST` gives IBM's compiler its options. Wise Owl COBOL ignores them and says so once
([COBOL9842](../../reference/diagnostics/cobol9842/)). The warning names first the options that can change what a
program does or how it is read, such as TRUNC, ARITH, NUMPROC and CURRENCY, and any option it does not know; check whether the program relies on one.

**$SET lines.** A line such as `$SET SOURCEFORMAT"FREE"` gives Micro Focus' compiler its options, anywhere in a source file or a copybook. `SOURCEFORMAT"FREE"` and
`SOURCEFORMAT"FIXED"` set the format of the lines that follow, at every edition. The format VARIABLE is not supported. Wise Owl COBOL ignores every other option and says so once, with the same warning. The lines
`$IF`, `$ELSE` and `$END` are refused; write `>>IF`, `>>ELSE` and `>>END-IF` (COBOL 2002 on).

## COPY libraries

`COPY name.` inserts the library text `name` at that point of the source. The compiler looks for the text in this order
(conformance statement, Annex A.1 item 40, which follows GnuCOBOL's order):

1. the compiler's current working directory;
2. each directory named by `--copy DIR`, in the order given;
3. with `--nist` only, the `copylib` directory beside the source file's directory.

The directory that holds the source file is searched only when it is one of those. A project that keeps its copybooks
beside its sources compiles from that directory, or names it with `--copy .`.

In each place the compiler tries the name as written, then with the suffixes `.CPY`, `.CBL`, `.COB`, `.cpy`, `.cbl` and
`.cob`, in that order, and uses the first file that exists. A name that already contains a period after its last
directory separator is tried only as written. `COPY name OF library` and `COPY name IN library` take the text from the
first searched place that has a subdirectory named `library`.

Given `lib/greeting.cpy`:

```cobol title="lib/greeting.cpy"
       01 GREETING PIC X(21) VALUE "Hello from a copybook".
```

and a program that copies it:

```cobol title="usecopy.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USECOPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY greeting.
       PROCEDURE DIVISION.
           DISPLAY GREETING
           STOP RUN.
```

this command compiles and runs the program:

```bash
cobol usecopy.cob --copy lib --run
```

```text title="Output"
Hello from a copybook
```

Without `--copy lib` the compile stops with `error COBOL3620: COPY copybook 'greeting' not found.
Searched: ...` followed by the places it looked.

Library text begins in the reference format in effect at the COPY statement (section 7.3.24.3 general rule 3). A
`>>SOURCE FORMAT` directive inside library text holds until the next directive or the end of that text, and then the
format reverts to the one in effect at the COPY statement (general rule 5).
