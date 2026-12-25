      *>--- conformance-case
      *> id: 2014-SR-14_9_47_2-7
      *> rules: [SR-14.9.51.3-7, 2014-SR-14.9.47.2-7,
      *>     2002-SR-14.8.47.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: write-from-operand-refusal-control
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "If the FILE phrase is specified, the FROM
      *> phrase shall also be specified and: a) identifier-1 shall be
      *> valid as a sending operand in a MOVE statement; b) literal-1
      *> shall be an alphanumeric, boolean, or national literal and
      *> shall not be a figurative constant." The marked line breaks
      *> it: an index data item is no sending operand of a MOVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "WFIDXF.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       01 IXD USAGE INDEX.
       01 NV PIC 9V9 VALUE 1.5.
       01 IV PIC 9 VALUE 2.
       01 LEN PIC 99 VALUE 8.
       01 BT.
          05 B1 PIC 1(3) USAGE BIT VALUE B"101".
          05 B2 PIC 1(8) USAGE BIT VALUE B"11110000".
       01 BG.
          05 B8 PIC 1(16) USAGE BIT VALUE B"1111111100000000".
       01 TBL.
          05 E PIC 1(8) USAGE BIT OCCURS 3 VALUE B"00001111".
       01 OT TYPEDEF STRONG.
          05 OT-X PIC X(4).
          05 OT-O USAGE OBJECT REFERENCE.
       01 OG TYPE OT.
       01 PT TYPEDEF STRONG.
          05 PT-X PIC X(4).
       01 PG TYPE PT.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F.
           MOVE "ABCD" TO PT-X OF PG.
           WRITE F-REC FROM W10.
<<         WRITE FILE F FROM IXD.
           WRITE FILE F FROM "ABC".
           WRITE FILE F FROM PG.
           WRITE FILE F FROM E (2).
           WRITE FILE F FROM B8 (1:8).
           WRITE FILE F FROM B1.
           CLOSE F.
           DISPLAY "OK".
           STOP RUN.
