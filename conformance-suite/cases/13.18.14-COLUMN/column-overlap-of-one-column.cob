      *>--- conformance-case
      *> id: column-overlap-of-one-column
      *> rules: [SR-13.18.14.3-8, 2014-SR-13.18.14.2-8,
      *>    2002-SR-13.16.14.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: column-overlap-of-one-column-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR8 a (§2014:13.18.14.2 SR8,
      *> §2002:13.16.14.2 SR8): "If any two or more items overlap
      *> each other, they shall each be subject to a different
      *> PRESENT WHEN clause." The first item has the columns 1 to
      *> 3 and the second begins in column 3: they share that one.
      *> Fails if the last column of the first item is compared
      *> with the first column of the second by "greater than"
      *> only. In the control the second item begins in column 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109B03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M109B03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "AAA".
<<         03  COLUMN 3 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
