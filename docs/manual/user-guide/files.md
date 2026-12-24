---
title: Files and I-O
description: The basics of file handling in a compiled program, where files are found, how text is encoded, and where the determinations are recorded.
sidebar:
  order: 7
---

This page covers what every program with files needs to know. Section 7 of the conformance
statement records each determination the standard leaves to the implementor, one Annex A.1 row at a time, and names
the test that proves it.

## Where a file is found

The operand of a SELECT's ASSIGN clause (a literal, a word, or the content of a data item named by USING) is mapped to
a host path (Annex A.1 items 71 and 73). A name that already contains a period, a slash or a backslash is the path as
written. Any other name is lowercased, given the extension `.txt` and placed in the current directory. A relative path is
relative to the current working directory of the process that runs the program. `ASSIGN TO DISK "a.dat"` and
`ASSIGN TO "a.dat"` name the same file; `DISK` and `PRINTER` are the only device classes, because every file is a file
of the host file system. This program writes one line to `notes.txt` and reads it back:

```cobol
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NOTES ASSIGN TO "notes.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS NOTES-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD NOTES.
       01 NOTE-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 NOTES-STATUS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT NOTES
           MOVE "price 5 €" TO NOTE-REC
           WRITE NOTE-REC
           CLOSE NOTES
           OPEN INPUT NOTES
           READ NOTES
           DISPLAY NOTE-REC
           CLOSE NOTES
           OPEN INPUT NOTES
           READ NOTES
           READ NOTES
           DISPLAY NOTES-STATUS
           STOP RUN.
```

It prints the record, then the status `10` of the second READ after the one record, the end-of-file condition. The
program creates only `notes.txt`. A data file never has a catalog or attribute file beside it: the attributes WiseOwl COBOL
validates when a file is opened are those its own bytes record (Annex A.1 item 129).

While a file is in use there may be a directory beside it whose name is `.wolk-` and 16 hexadecimal digits. It holds the locks
of the run units that share the file, where the operating system needs a file for them, and the commit journal of a sequential
file under APPLY COMMIT. It goes away when the last program closes the file. A program that was killed can leave it behind; the
next program that opens the file rolls the unfinished transaction back from the journal and removes the directory. Never delete
or move it yourself, and copy or back up a file only when no such directory is beside it: without its journal, a file whose
program was killed keeps the records of the unfinished transaction.

## How text is encoded

- **Line sequential files** are UTF-8 text with no CODE-SET clause: the `€` above is written as the three bytes
  `E2 82 AC`, trailing spaces of the record are not written, and each line ends with the host's newline (CR LF on
  Windows, LF on Linux and macOS).
- **Sequential record files and report files** with no CODE-SET clause hold one byte per character position in ISO/IEC
  8859-1. A character above U+00FF has no such byte, and WiseOwl COBOL never writes a substitute for it silently (Annex
  A.1 items 31, 146 and 159).
- **National items** (`PIC N`, USAGE NATIONAL) are two bytes per character position, UTF-16 with the high-order byte
  first.

## When a record is in the file

After a WRITE with status `00` to a relative or indexed file, the record is with the operating system: a program that is killed
the next moment does not lose it. The same holds for a sequential or line sequential file that another connector may open, and
at each COMMIT. A sequential file that no one shares, which is the default, keeps its last records in a buffer of 4,096 bytes
(`RESERVE n AREAS` makes it n times that). The buffer goes to the file when it is full, at CLOSE, when the program opens another
file or waits in an ACCEPT or a CONTINUE AFTER, and when the program ends, also when a runtime error or Ctrl+C ends it.
A program that is killed loses at most the records in the buffer. The file it leaves always ends after a whole record.

To have every record in the file at its own WRITE, say `SHARING WITH READ ONLY` in the SELECT entry, or in the OPEN statement. A million
WRITEs of 80 bytes then take about 3.5 seconds instead of 0.3. Surviving a power failure takes APPLY COMMIT and a COMMIT, which wait for the
disk.

## Files that are damaged or incomplete

| What is wrong | What the program gets |
|---|---|
| a file of variable-length records ends inside a record, or a record length is damaged | `39` at OPEN EXTEND, or at any OPEN when it is the first record; otherwise `30` at the READ that reaches it, never the end-of-file status `10` |
| the length of a file of fixed-length records is no multiple of the record | `39` at OPEN EXTEND; with INPUT, `04` at the READ of the incomplete last record |
| the last line of a line sequential file has no line end | nothing: it is a record, and an EXTEND ends it before it adds one |
| a page of a relative or indexed file is damaged | `30` at the statement that reads it. One damaged page of the three that describe the file is repaired without loss; with two the OPEN is `30` |

An OPEN that is refused leaves the file as it was.

## Closing files

Every file the run unit has open is closed when the run unit ends, normally or at a `STOP RUN` (ISO/IEC 1989:2023
section 14.6.11, general rule 2). A program called from a .NET host has its files closed when its run unit ends, which
is when `RunUnit.Run` returns or a `STOP RUN` ends it; see [Run units and STOP RUN](../run-units/).

## Settings for a run

[Environment variables](../environment-variables/#files) lists the variables that change how a compiled program uses its files.
With `WISEOWL_COBOL_KEYCHECK=OFF` a program opens an indexed file whose keys differ from the ones the program declares, instead of
getting I-O status 39. `WISEOWL_COBOL_IO_TRACE` writes every I-O status of the run to a file. Two more variables bound the memory of a
SORT or MERGE and name the directory of its temporary files.

## Where to read more

The conformance statement carries the rest: the limits of a relative or indexed file (item 107), record sizes on the
medium (item 146), sharing and record locking (the Annex A.4.7 row, which is claimed for every organization), and
commit and rollback (the Annex A.4.3 row).
