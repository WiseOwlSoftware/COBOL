      *>--- conformance-case
      *> id: column-third-item-out-of-order
      *> rules: [SR-13.18.14.3-7, 2014-SR-13.18.14.2-7,
      *>    2002-SR-13.16.14.2-7, 1985-SR-XIII.3.11.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1222-column-out-of-order-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR7 (§2014:13.18.14.2 SR7,
      *> §2002:13.16.14.2 SR7): "any two or more absolute items
      *> defined using column numbers that are not in increasing
      *> numerical order shall be subject to a different PRESENT
      *> WHEN clause." The columns are 1, 20 and 10, and there is
      *> no PRESENT WHEN clause. Fails if only the first two items
      *> are compared, or each item with the first one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109B01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M109B01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
           03  COLUMN 20 PIC X VALUE "B".
<<         03  COLUMN 10 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
