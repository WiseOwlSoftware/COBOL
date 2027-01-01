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

```cobol title="fil.cob" edition=2023 format=fixed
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

```text title="Output"
price 5 €
10
```

It prints the record, then the status `10` of the second READ after the one record, the end-of-file condition. The
program creates only `notes.txt`. A data file never has a catalog or attribute file beside it: the attributes Wise Owl COBOL
validates when a file is opened are those its own bytes record (Annex A.1 item 129).

While a file is in use there may be a hidden directory beside it whose name is `.wolk-` and 16 hexadecimal digits. It holds the locks
of the programs that share the file, where they need a file of their own, and what a COMMIT needs (see [Transactions](#transactions)). It goes
away when the last program closes the file.

**Never delete, move or change it.** A program that was killed can leave it behind, and it may then hold records that a COMMIT has made permanent
and that are not in the data file yet. The next program that opens the file puts them there and removes the directory. So copy or back up a file only when no such directory is beside it. If one
is there and no program is running, open and close the file with a program first. A file in it whose name begins with `orphan-` stays until you remove it: it has the records of a COMMIT whose
data file was deleted or replaced before they were written, and a message on the standard error stream has named it.

Do not use a sequential file with programs compiled with 1.0.0-preview.1 or 1.0.0-preview.2 and with a later version at the same time: nothing keeps them apart, and records can be
lost. Compile the programs that share a file with one version. If a program of an earlier preview was killed while it had a file under APPLY COMMIT, let a program of that version open the file once
before you change over.

## How text is encoded

- **Line sequential files** are UTF-8 text with no CODE-SET clause: the `€` above is written as the three bytes
  `E2 82 AC`, trailing spaces of the record are not written, and each line ends with the host's newline (CR LF on
  Windows, LF on Linux and macOS).
- **Sequential record files and report files** with no CODE-SET clause hold one byte per character position in ISO/IEC
  8859-1. A character above U+00FF has no such byte, and Wise Owl COBOL never writes a substitute for it silently (Annex
  A.1 items 31, 146 and 159).
- **National items** (`PIC N`, USAGE NATIONAL) are two bytes per character position, UTF-16 with the high-order byte
  first, except in a line sequential file, where they are UTF-8 text like the rest of the line.

## When a record is in the file

After a WRITE with status `00` to a relative or indexed file, the record is with the operating system: a program that is killed
the next moment does not lose it. The same holds for a sequential or line sequential file that another connector may open, and
at each COMMIT. A sequential file that no one shares, which is the default, keeps its last records in a buffer of 4,096 bytes
(`RESERVE n AREAS` makes it n times that). The buffer goes to the file when it is full, at CLOSE, when the program opens another
file or waits in an ACCEPT or a CONTINUE AFTER, and when the program ends, also when a runtime error or Ctrl+C ends it.
A program that is killed loses at most the records in the buffer. The file it leaves nearly always ends after a whole record. A kill in the middle of a write can leave a part of one at the end
([Files that are damaged or incomplete](#files-that-are-damaged-or-incomplete) says what the next program gets then).

To have every record in the file at its own WRITE, say `SHARING WITH READ ONLY` in the SELECT entry, or in the OPEN statement (COBOL 2002 and later). A million
WRITEs of 80 bytes then take about 3.5 seconds instead of 0.3. To survive a power failure as well, use APPLY COMMIT and COMMIT, which wait for the
disk.

## Transactions

In COBOL 2023 an I-O-CONTROL entry `APPLY COMMIT ON file-name ...` puts files under commit control. COMMIT makes their changes since the
last COMMIT permanent, and ROLLBACK takes them back. The end of the program commits, and an abnormal end rolls back.

**A COMMIT over several files is one step.** All files get their changes, or none does. That holds for files of every organization together,
and also when the program is killed or the power fails in the middle of the COMMIT.

| What happens | What the files have afterwards |
|---|---|
| the program is killed before COMMIT | the state of the last COMMIT |
| the program is killed during COMMIT | all changes of that COMMIT, or none, in every file |
| the program is killed after COMMIT | everything that was committed |
| the power fails after COMMIT has ended | everything that was committed. COMMIT waits for the disk |
| the power fails during COMMIT | all changes of that COMMIT, or none, in every file |

The next OPEN of a file finishes what a killed program left, before the program sees the first record. That OPEN needs the right to write the
file and its directory. Without it, and when a COMMIT is unfinished, the OPEN gives `30`, a message on the standard error stream names the file, and nothing is lost.
When COMMIT itself gives `30`, the message says which of two things happened: the changes are rolled back, or they are committed and the disk did not take all of them yet.

**What other programs see.** Until the COMMIT nobody else sees a change to a sequential file. They read and add records beside the transaction and never wait for it.
Your added records come behind theirs. A record you have rewritten is locked until the COMMIT: another REWRITE of it, and a READ without IGNORING LOCK, gives `51`.

**One COMMIT waits once for the disk** in the usual case, a sequential file that the program keeps open. Each further file adds one wait, and so do the first COMMIT
on a file and its last CLOSE. To write many records fast, COMMIT after every few hundred, not after each.

### What to avoid

- **Give a shared file one name.** Let all programs that use a file under APPLY COMMIT open it by the same path, not one of them through a hard link to the file. (A symbolic link leads to the one file and is safe.) A program that uses another name
  does not see that a COMMIT is unfinished. After a kill in the middle of a COMMIT it can find incomplete records, and after a power failure its own added record can be lost when it
  equals one of the COMMIT. Do not open a file by two names while a program replaces it with OPEN OUTPUT: a reader by the other name goes on in the middle of the new content.
- **Do not edit the file with another tool** while programs use it, or before the next program has opened it after a power failure.
- **Do not rewrite a file both in and out of transactions** when a power failure matters. A REWRITE outside a transaction promises nothing about the disk: after
  a power failure the record can have its last committed value again, or stand in the file beside it.
- A program that is killed in the moment in which its OPEN creates a file can leave the file empty.

**Network drives.** Programs on several computers can share a file on a network drive when the drive carries byte-range locks to its server (SMB does, and NFS version 4). A COMMIT there waits for the disk
more often. This has been tested on the disks of one computer only, so test your own drive first. On macOS, which has no locks on parts of a file, no other program can write to a sequential file that a
program has open under APPLY COMMIT: its OPEN gives `61`.

## Files that are damaged or incomplete

| What is wrong | What the program gets |
|---|---|
| a file of variable-length records ends inside a record, because a program was killed while it wrote that record | the records before it. READ gives `10` there, and a message on the standard error stream says how many bytes are left out. That WRITE never ended, so no program was told `00` for it. OPEN EXTEND, or the next WRITE of a program that has the file open, removes the unfinished record and adds its own. Before that it watches the file for two seconds. When the file grows meanwhile, another tool is still writing it: nothing is removed, and the statement gives `30` unless the last record is whole by then |
| such a file holds only the beginning of its first record, and no whole one | no record: READ gives `10`, with the same message. Nothing shows that this is a file of variable-length records at all, so nothing is removed: OPEN EXTEND gives `39`, or `30` when there are fewer than four bytes, and so does any other attempt to add a record (`30`). OPEN OUTPUT, or removing the file, starts it anew |
| a record length in the middle of such a file is damaged | `30` at the READ that reaches it, never the end-of-file status `10`, and nothing is removed. OPEN EXTEND gives `30` too when it finds the damage; in a large file it reads only the end, and may not. A wrong length that happens to end where another record ends cannot be told from a right one, and a wrong length of the very last record cannot be told from a record that was not finished |
| the first record length of such a file is larger than the file, and no length that the program describes | `39` at any OPEN but OUTPUT |
| the length of a file of fixed-length records is no multiple of the record | `39` at OPEN EXTEND; with INPUT, a notice on the standard error stream at the OPEN, and `04` at the READ of the incomplete last record. See below for what to do |
| the last line of a line sequential file has no line end | nothing: it is a record, and an EXTEND ends it before it adds one |
| a page of a relative or indexed file is damaged | `30` at the statement that reads it |
| one of the first two pages of a relative or indexed file is damaged | nothing: each of the two describes the file, one is enough, and no record is lost. A program that changes the file writes the other again |
| both of them are damaged | `30` at OPEN |
| a program was killed with a relative or indexed file open, and after that the part with its last changes was damaged | nothing: the file has the changes up to the damage. It looks like a file whose last changes a power failure took |
| a relative or indexed file is cut short | `30` at OPEN, or at the statement that needs a missing page |

**A file of fixed-length records that gives `39` at OPEN EXTEND** was written with another record length or with `WRITE ... ADVANCING` (see below), or it ends in a part of a record, because a program was killed in a write.
First check that the record length in the program is the one the file was written with. Divide the size of the file by it: when the whole number that results is the number of records you expect, the
rest is the part of the last one. That WRITE never ended. Make a copy of the file, and then cut the part off. For a record of 80 bytes this is `truncate -s /80 stock.dat` on Linux, and in PowerShell:

```powershell
$f = [IO.File]::Open("D:\data\orders\stock.dat", "Open")
$f.SetLength($f.Length - $f.Length % 80)
$f.Close()
```

A program can do the same: it reads the file with OPEN INPUT, writes every record whose READ gives `00` to a new file, and stops at `04` or `10`.

Do not add records to a file while another tool is copying it. A tool that pauses for more than two seconds in the middle of a record looks like a program that was killed.

A status that begins with `3` stays with the open file. After a READ, WRITE, REWRITE, DELETE or START has given `30` or `34`, every later statement for that
file gives the same status and does nothing, until the program closes the file and opens it again. That is so when the cause is gone, too: a WRITE that
found the disk full gives `30` or `34`, and so does the next one after you have made space. CLOSE the file, OPEN it, and go on with the record that was refused. The CLOSE
also sends the records that were still in the buffer, so look at its status as well.

An OPEN that is refused leaves the file as it was. To go on, restore the file from a backup, or start again with an empty one: OPEN OUTPUT creates the
file anew whatever its state, and DELETE FILE removes it, after which an OPTIONAL file is created by OPEN I-O. A file of 0 bytes is an empty file.

A power failure can take the last changes to a relative or indexed file whose program had neither committed nor closed it. The next OPEN is successful and gives the file as it
was after one of the program's statements: no statement is there in part, none is there without those before it, and everything up to the last COMMIT or CLOSE is there. The I-O status cannot say
that changes are missing. A program that has to know writes its own progress into a record of the file, or uses APPLY COMMIT.

A file written with `WRITE ... ADVANCING` holds line ends beside its records. A program that opens the same file EXTEND and has no `ADVANCING` on it
describes records of one fixed length, which the size of the file contradicts: the OPEN is `39`. Write `ADVANCING` in both programs, or make the
file line sequential.

A name that is a symbolic link stands for the file the link names, and so does a path through a link to a directory. Every OPEN follows the links as they are then. Programs that come by a link and
programs that come by the file's own path share its locks and its transactions. While the file does not exist, OPEN INPUT, I-O and EXTEND give `35`, or `05` when the
file is OPTIONAL, and OPEN OUTPUT creates it where the link points. OPEN OUTPUT of a file that exists gives that file new content and leaves the link. DELETE FILE removes the link and leaves the file
it names. Under APPLY COMMIT that file then has what the last COMMIT left: what the program changed in it since is dropped. Links that lead in a circle give `30`.

## Closing files

Every file the run unit has open is closed when the run unit ends, normally or at a `STOP RUN` (ISO/IEC 1989:2023
section 14.6.11, general rule 2). A program called from a .NET host has its files closed when its run unit ends, which
is when `RunUnit.Run` returns or a `STOP RUN` ends it; see [Run units and STOP RUN](../run-units/).

When that CLOSE cannot write the last records of a file, for example because the disk is full, no statement is left to give the program a status. A message on the
standard error stream then names the file and the I-O status, and the process ends with exit status 1 unless the program gave a status of its own. A
program that wants to handle the error closes its files itself and looks at the FILE STATUS item.

## Settings for a run

[Environment variables](../environment-variables/#files) lists the variables that change how a compiled program uses its files.
With `WISEOWL_COBOL_KEYCHECK=OFF` a program opens an indexed file whose keys differ from the ones the program declares, instead of
getting I-O status 39. `WISEOWL_COBOL_IO_TRACE` writes every I-O status of the run to a file. Two more variables bound the memory of a
SORT or MERGE and name the directory of its temporary files.

## Where to read more

The conformance statement carries the rest: the limits of a relative or indexed file (item 107), record sizes on the
medium (item 146), sharing and record locking (the Annex A.4.7 row, which is claimed for every organization), and
commit and rollback (the Annex A.4.3 row). [File types](../file-types/) describes each organization, how it is stored, sharing,
locking, commit and the I-O status values.
