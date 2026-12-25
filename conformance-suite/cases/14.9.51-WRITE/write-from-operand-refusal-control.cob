      *>--- conformance-case
      *> id: write-from-operand-refusal-control
      *> rules: [SR-14.9.51.3-4, 2014-SR-14.9.47.2-4,
      *>     2002-SR-14.8.47.2-4, SR-14.9.51.3-7, 2014-SR-14.9.47.2-7,
      *>     2002-SR-14.8.47.2-7, SR-14.9.51.3-8, 2014-SR-14.9.47.2-8,
      *>     2002-SR-14.8.47.2-8, SR-14.9.51.3-9, 2014-SR-14.9.47.2-9,
      *>     2002-SR-14.8.47.2-9, SR-14.9.51.3-10, 2014-SR-14.9.47.2-10,
      *>     2002-SR-14.8.47.2-10, SR-14.9.51.3-11,
      *>     2014-SR-14.9.47.2-11, 2002-SR-14.8.47.2-11,
      *>     2002-SR-14.8.47.2-6, 2014-SR-14.9.47.2-6, SR-14.9.51.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused FROM operands of a WRITE
      *> statement (ISO 14.9.51.3 SR4 and SR7 to SR11, and SR6 of the
      *> 2002 text).
      *> SR6 holds "If record-name-1 is specified". NV is noninteger, so
      *> no MOVE sends it to the alphanumeric record F-REC, but it is a
      *> valid sending operand of a MOVE statement, all that SR7 a) asks
      *> with the FILE phrase. A compiler that checks it against the
      *> record of the file refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WFROK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C4WFROKF.dat".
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
           WRITE FILE F FROM W10.
           WRITE FILE F FROM "ABC".
           WRITE FILE F FROM PG.
           WRITE FILE F FROM E (2).
           WRITE FILE F FROM B8 (1:8).
           WRITE FILE F FROM B1.
           WRITE FILE F FROM NV.
           CLOSE F.
           DISPLAY "OK".
           STOP RUN.
