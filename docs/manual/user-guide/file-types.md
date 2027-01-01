---
title: File types
description: The file organizations of Wise Owl COBOL, how each is stored, what it can hold, how files are shared, locked and committed, and the I-O status values.
sidebar:
  order: 14
---

This page describes each kind of file a program can use. [Files and I-O](../files/) covers what every program with files
needs: where a file is found, how text is encoded, when a record is on the disk and what a damaged file gives. The
conformance statement records each determination the standard leaves to the implementor; this page names the items it
takes them from.

A physical file is one file of the host file system. Wise Owl COBOL writes no catalog, index or attribute file beside it.

| Organization | Access modes | Open modes |
|---|---|---|
| sequential (record sequential) | sequential | INPUT, OUTPUT, EXTEND, I-O |
| line sequential | sequential | INPUT, OUTPUT, EXTEND, I-O |
| relative | sequential, random, dynamic | INPUT, OUTPUT, I-O, EXTEND |
| indexed | sequential, random, dynamic | INPUT, OUTPUT, I-O, EXTEND |
| sort-merge (`SD`) | none: SORT, MERGE, RELEASE and RETURN use it | none |
| report (`FD` with REPORT) | written by INITIATE, GENERATE and TERMINATE | OUTPUT, EXTEND |

A statement that the open mode or the access mode does not allow is unsuccessful with a status of the `4x` class.

## Which edition

Which elements an edition has is in the [edition matrix](../../reference/editions/). For files:

| Element | From |
|---|---|
| sequential, relative, indexed, sort-merge and report files | COBOL-85 |
| the SHARING clause and phrase, LOCK MODE, record-lock phrases, RETRY, UNLOCK | 2002 |
| READ PREVIOUS, START FIRST and LAST, START with a length, SORT of a table | 2002 |
| `ORGANIZATION LINE SEQUENTIAL` and `ORGANIZATION RECORD SEQUENTIAL` | 2023 |
| DELETE FILE, the SUPPRESS WHEN phrase of an alternate key, APPLY COMMIT, COMMIT and ROLLBACK | 2023 |

A program compiled with `--std` below the edition of an element it uses is refused (COBOL0900).

## Sequential files

Records are read and written in order. A fixed-length record is stored as its bytes and nothing else, so a file of `n`
records of 80 bytes is `80 n` bytes. A variable-length record (RECORD IS VARYING, or record descriptions of
different sizes with dynamic-length items) is stored as a 4-byte little-endian length followed by the record
(Annex A.1 item 151). OPEN I-O allows REWRITE of the record last read; a rewritten record keeps its length, and a
different length is status `44`. A WRITE past the end of the medium is status `34`.

A file written by another compiler as plain fixed-length records can be read as it is. A file with a different
variable-record framing cannot.

## Line sequential files

A line sequential file is UTF-8 text, one record per line, with the host's line ending. Trailing spaces of a record are
not written. It can be read and written by any text editor. Reading a line longer than the record is status `06`, and the
next READ gives the rest of the line. A record that holds a character the file cannot take is status `71` on a WRITE or
REWRITE.

`ORGANIZATION LINE SEQUENTIAL` is a COBOL 2023 element, so compile it at `--std 2023` (the default). At an earlier
edition, write `RECORD DELIMITER IS LINE-SEQUENTIAL` in the SELECT entry of a sequential file to get such a text file. Its
records then follow other rules: a record is written with its trailing spaces, and a READ of a line longer than the
record is status `04` and drops the rest of the line (Annex A.1 item 150).

Describe every item of the record as text. An ordinary group is an alphanumeric record, and its bytes are its
characters: a binary or packed item in it, or a national item (`PIC N`, two bytes for each character), puts bytes in the
line that are not text, and the WRITE is status `71`. For national text, describe the record as a national item or as a
group with `GROUP-USAGE IS NATIONAL`. In a record that has other items too, use an alphanumeric item and MOVE
`FUNCTION DISPLAY-OF` of the national text to it.

## Relative files

A relative file is a set of numbered record slots. The RELATIVE KEY data item holds the slot number: it selects the
slot in random and dynamic access, and receives it in sequential access. An empty slot takes no room. READ NEXT returns
the next occupied slot in number order; a random READ of an empty slot is status `23`; a sequential READ whose slot
number does not fit the key item is status `14`.

## Indexed files

An indexed file holds its records by a prime record key and any number of alternate record keys, each of which may
allow duplicates (`WITH DUPLICATES`). Records with equal alternate keys are returned in the order they were written.
READ, START, REWRITE and DELETE work by key, in either direction.

```cobol title="idxdemo.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT STOCK ASSIGN TO "stock.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS S-PART
               ALTERNATE RECORD KEY IS S-BIN WITH DUPLICATES
               FILE STATUS IS S-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD STOCK.
       01 STOCK-REC.
          05 S-PART PIC X(4).
          05 S-BIN  PIC X(2).
          05 S-QTY  PIC 9(3).
       WORKING-STORAGE SECTION.
       01 S-STATUS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT STOCK
           MOVE "B200A1005" TO STOCK-REC
           WRITE STOCK-REC
           MOVE "A100A1007" TO STOCK-REC
           WRITE STOCK-REC
           DISPLAY "duplicate alternate: " S-STATUS
           WRITE STOCK-REC
           DISPLAY "duplicate prime: " S-STATUS
           CLOSE STOCK
           OPEN INPUT STOCK
           MOVE "A1" TO S-BIN
           START STOCK KEY IS EQUAL TO S-BIN
           READ STOCK NEXT
           DISPLAY "first of bin A1: " S-PART " " S-STATUS
           CLOSE STOCK
           STOP RUN.
```

It prints:

```text title="Output"
duplicate alternate: 02
duplicate prime: 22
first of bin A1: B200 02
```

## How relative and indexed files are stored

Both organizations use one engine. The file is a sequence of 4,096-byte pages. An indexed file has a B+ tree for the prime key, with the records, and
one for each alternate key. The records of a relative file are in slots of one size, and the slot is found from the record number. The format is Wise Owl COBOL's own.
A file of another format, including a file made by another compiler, is refused at OPEN with status `39`, and the file is
left as it was. Copy a relative or indexed file only when no program has it open.

A file made with 1.0.0-preview.1 or preview.2 is read as it is by OPEN INPUT. The first OPEN that may write gives it the format of this version, in place, and from then on the
programs of those previews refuse it with status `39`. The conversion reads the whole file once.

A keyed READ, WRITE, REWRITE or DELETE reads a number of pages that grows with the depth of the tree, not with
the number of records, and OPEN does not read the records. A statement that changes the file adds one short entry to a log, which is part of the file. The changed pages are written later, many at once, beside
those they replace. So a program that is killed leaves the file as it was after its last completed statement
([Files and I-O](../files/#files-that-are-damaged-or-incomplete) says what a power failure can take).

The file is larger than its records. An indexed file that was loaded in random order has pages that are about 60 % full. Beside them it has the log and pages that are
free again, together at most about 120 MB however large the file is: 60 to 75 MB in a file of 1,000,000 records, and up to about 20 MB in a small one that changes much. They are used again, so a program that changes the same records over and over does not make the file grow.

The pages that a program uses stay in memory: at most an eighth of the memory of the machine and at most 256 MB, for all its files together. The program itself takes memory beside them. `WISEOWL_COBOL_STORE_CACHE` sets another limit
([Environment variables](../environment-variables/#files)). A program that reads a large file in random order is faster with more.

What a statement takes depends on the disk, on what else the computer does, and on how many keys the file has. The table has measured times, in microseconds (millionths of a second) for one statement,
from the fastest run to the slowest. Each run loaded an indexed file of 1,000,000 records of 80 bytes in random order, and then read, rewrote and deleted 100,000 records chosen at random. Nobody else had the file
open. The computer had an Intel Core i9-13900K, 128 GB of memory and NVMe solid-state disks. Linux ran in WSL 2 on it. Other programs were busy at the time, so the ranges are wide.

| | WRITE | READ | REWRITE | DELETE |
|---|---|---|---|---|
| Linux (ext4), prime key only | 8 to 17 | 3 to 9 | 8 to 18 | 7 to 14 |
| Linux (ext4), one alternate key | 14 to 34 | 3 to 6 | 9 to 26 | 14 to 41 |
| Linux (ext4), three alternate keys | 42 to 69 | 5 to 14 | 12 to 25 | 42 to 71 |
| Windows (NTFS), prime key only | 14 to 16 | 6 to 7 | 19 to 27 | 19 to 34 |
| Windows (NTFS), one alternate key | 32 to 45 | 7 to 10 | 20 to 52 | 40 to 62 |

The REWRITE statements left the alternate keys as they were. One that changes an alternate key takes longer. When the disk cannot take the changed pages as fast as the program changes them, the program waits for it. On a disk that is fully busy a single statement or CLOSE on a relative or indexed file can take seconds, because the changes are brought to the disk in between: up to 9 seconds were measured while two programs wrote gigabytes to the same disk.

The limits are the host's: a WRITE or REWRITE that would take the file past the largest file the file system holds, or
past 16 TiB, is status `24`, and the file is unchanged (Annex A.1 item 107).

## Sort-merge files

SORT and MERGE order records, taken from a file (USING) or from an input procedure (RELEASE), and give them to a file
(GIVING) or to an output procedure (RETURN). Records with equal keys come back in the order they entered. A SORT of a
table (2002) orders the entries of a table in storage and needs no file.

```cobol title="srtdemo.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK ASSIGN TO "work".
           SELECT OUTF ASSIGN TO "out.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD WORK.
       01 W-REC.
          05 W-KEY PIC X(3).
          05 W-NO  PIC 9.
       FD OUTF.
       01 O-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 AT-END-FLAG PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           SORT WORK ON ASCENDING KEY W-KEY
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS FILL-SORT
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL AT-END-FLAG = 1
               READ OUTF
                   AT END MOVE 1 TO AT-END-FLAG
                   NOT AT END DISPLAY O-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
       FILL-SORT.
           MOVE "bbb1" TO W-REC
           RELEASE W-REC
           MOVE "aaa2" TO W-REC
           RELEASE W-REC
           MOVE "bbb3" TO W-REC
           RELEASE W-REC.
```

It prints:

```text title="Output"
aaa2
bbb1
bbb3
```

A SORT or MERGE keeps at most `WISEOWL_COBOL_SORT_MEMORY` bytes of records in memory (128 MiB unless set, and
never less than 64 KiB) and writes the rest, as sorted runs, to temporary files in `WISEOWL_COBOL_SORT_TMPDIR` or the host's temporary
directory, which it removes. A temporary file that cannot be written ends the run unit with a message naming the
directory. See [Environment variables](../environment-variables/).

## Report files

A file whose description names a REPORT holds the lines the report writer produces: one line is one record, each
character one byte of ISO/IEC 8859-1, followed by the host's line ending, and a form feed where a new page begins
(Annex A.1 item 159).

## Sharing and record locking

A file that a run unit has open can be shared or held against other programs, in this run unit and in others. The mode
comes from the OPEN statement's SHARING phrase or from the file's SHARING clause:

- `SHARING WITH ALL OTHER`: others may open the file in any mode that the table of §14.9.27.4 allows;
- `SHARING WITH READ ONLY`: others may only read;
- `SHARING WITH NO OTHER`: no one else may open it.

With neither, OPEN INPUT takes `READ ONLY` and every other open mode takes `NO OTHER` (Annex A.1 item 77). An OPEN that
the mode refuses is status `61`, and a DELETE FILE of a file another connector has open is `62`. COBOL-85 has no file
sharing: at `--std 85` a second OPEN of a file the run unit has open is status `41`.

Under WSL, file sharing and APPLY COMMIT work on the Linux disk and on a mounted Windows drive (`/mnt/c`).

Record locks are taken only through a file whose SELECT entry has a LOCK MODE clause, open in a sharing mode other than
`NO OTHER`. A file without the clause takes none, but still respects the locks of others (Annex A.1 item 153). A
statement that meets a record another file connector has locked is status `51`; a RETRY phrase tries again, every 100
milliseconds against another run unit, for at most one day. A run unit holds at most 255 record locks and one
file connector at most 15 (status `53` and `54`, Annex A.1 items 154 and 155); the locks of a file under APPLY COMMIT do
not count. A READ of a file that other programs may have open asks each time whether another program has locked a
record; `SHARING WITH NO OTHER` does without that question. Status `52`, deadlock, is detected only
for `RETRY FOREVER` waiting on a record that another connector of the same run unit holds (item 109).

```cobol title="shrdemo.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ONE-F ASSIGN TO "acct.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS S1.
           SELECT TWO-F ASSIGN TO "acct.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD ONE-F.
       01 R1 PIC X(4).
       FD TWO-F.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 K1 PIC 9 VALUE 1.
       01 K2 PIC 9 VALUE 1.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT ONE-F
           MOVE "AAAA" TO R1
           WRITE R1
           CLOSE ONE-F
           OPEN I-O ONE-F
           OPEN I-O TWO-F
           READ ONE-F WITH LOCK
           READ TWO-F
           DISPLAY "locked by the other connector: " S2
           UNLOCK ONE-F
           READ TWO-F
           DISPLAY "after UNLOCK: " S2
           CLOSE ONE-F TWO-F
           STOP RUN.
```

It prints:

```text title="Output"
locked by the other connector: 51
after UNLOCK: 00
```

## Commit and rollback

`I-O-CONTROL. APPLY COMMIT ON file-name.` puts a file under commit control (2023). COMMIT makes the changes since the
last COMMIT permanent; ROLLBACK undoes them. ROLLBACK also closes a file that was opened after the last COMMIT and gives
the FILE STATUS items the values they had then, so a program that goes on after a ROLLBACK needs a COMMIT after the OPEN,
or opens the file again. Commit control applies to sequential, line sequential, relative and indexed files. A
run unit that ends normally commits, one that ends abnormally rolls back, and the changes that a killed run unit had not
committed are gone when the next program opens the file. [Transactions](../files/#transactions) says what a COMMIT over several files promises, and what a
kill and a power failure can cost.

```cobol title="comdemo.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LEDGER ASSIGN TO "ledger.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS S1.
       I-O-CONTROL.
           APPLY COMMIT ON LEDGER.
       DATA DIVISION.
       FILE SECTION.
       FD LEDGER.
       01 L-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 AT-END-FLAG PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LEDGER
           MOVE "opening" TO L-REC
           WRITE L-REC
           COMMIT
           MOVE "mistake" TO L-REC
           WRITE L-REC
           ROLLBACK
           MOVE "correct" TO L-REC
           WRITE L-REC
           COMMIT
           CLOSE LEDGER
           OPEN INPUT LEDGER
           PERFORM UNTIL AT-END-FLAG = 1
               READ LEDGER
                   AT END MOVE 1 TO AT-END-FLAG
                   NOT AT END DISPLAY L-REC
               END-READ
           END-PERFORM
           CLOSE LEDGER
           STOP RUN.
```

It prints:

```text title="Output"
opening
correct
```

## I-O status

A file's FILE STATUS item receives two characters after every statement. The first is the class: `0` successful, `1` at
end, `2` invalid key, `3` permanent error, `4` logic error, `5` record operation conflict, `6` file sharing conflict,
`7` invalid record content, `9` implementor-defined (§9.1.13).

| Status | Condition | Organizations |
|---|---|---|
| `00` | success | all |
| `02` | success, and a duplicate key was met | indexed |
| `04` | the record read is shorter or longer than the file allows | all but line sequential |
| `05` | the OPTIONAL file is absent (OPEN), or the file to delete is absent | all |
| `06`, `09` | a line longer than the record; a character the file cannot hold | line sequential |
| `07` | a tape or unit phrase on a file that is not on one | sequential |
| `10` | end of file | all, sequential READ |
| `14` | the relative record number does not fit the key item | relative |
| `21` | the prime key changed between sequential READ and REWRITE, or a WRITE in sequential access is out of ascending key order | indexed |
| `22` | the key already exists | relative, indexed |
| `23` | no record with that key | relative, indexed |
| `24` | the file would pass its boundary, or the record number of a sequential WRITE does not fit the key item | relative, indexed |
| `30` | permanent error, for example damage or a failing medium | all |
| `31` | the name given by `ASSIGN ... USING` is unusable | all |
| `34` | the sequential file would pass its boundary; a random WRITE has a relative key below 1 or above 2,147,483,647 (`24` at COBOL-85 and 2002) | sequential, line sequential, relative |
| `35` | the file does not exist | all |
| `37` | the file does not allow the open mode, or access is refused | all |
| `38` | the file was closed WITH LOCK, a phrase that COBOL 2023 does not have | all |
| `39` | the file's attributes conflict with the program's | all |
| `41`, `42` | OPEN or DELETE FILE of an open file; CLOSE or UNLOCK of a closed one | all |
| `43` | REWRITE or DELETE without a successful READ before it | all |
| `44` | a record length the file does not allow | all |
| `45` | the record matches no SELECT WHEN clause of the file's record descriptions | files with SELECT WHEN |
| `46` | a sequential READ with no valid next record | all |
| `47`, `48`, `49` | READ or START, WRITE, or REWRITE and DELETE in the wrong open mode | all |
| `51`, `52`, `53`, `54` | the record is locked; deadlock; too many locks | files with record locking |
| `61`, `62` | the OPEN or DELETE FILE conflicts with another connector | all |
| `71` | a character a line sequential file cannot hold, on a WRITE | line sequential |
| `90` | a LINAGE value that is not valid | files with LINAGE |
| `91` | a character with no byte in a file of one byte per character | sequential, relative, indexed |
| `9A` | a key outside the locale's collating sequence | indexed |
| `9B` | the evaluation of an operand of the statement raised an exception condition | all |

The values `06`, `09` and `71` are new in COBOL 2023. A program compiled for an earlier edition gets `04`, `00` and `99` in
their place.

A statement that ends with a status of class `3`, `4`, `7` or `9` is fatal: the run unit continues when the file has a
FILE STATUS clause or a USE procedure that applies, and ends otherwise, unless checking for the exception condition is on
(see [Exceptions](../exceptions/); Annex A.1 item 103).
