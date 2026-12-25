      *>--- conformance-case
      *> id: column_items_under_one_present_when
      *> rules: [2014-SR-13.18.14.2-7, 2002-SR-13.16.14.2-7,
      *>    SR-13.18.14.3-7, 2014-SR-13.18.14.2-8,
      *>    2002-SR-13.16.14.2-8, SR-13.18.14.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.2 SR7 and SR8. The control of
      *> 2014-SR-13_18_14_2-7, -7-2, -8, -8-2, -8-4 and -8-5: the same
      *> entries with the items of each line in increasing order,
      *> without an overlap and within the 20 columns of the page. The
      *> two relative items end in column 20.
      *> Nothing asks for a PRESENT WHEN clause then, and one clause
      *> for two items, or a clause for one of them, is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSHRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colshrd.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1 PRESENT WHEN WS-ON = 1.
               05  COLUMN 3 PIC X(4) VALUE "AAAA".
               05  COLUMN 10 PIC X VALUE "B".
           03  LINE PLUS 1.
               05  COLUMN 3 PIC X(4) VALUE "AAAA".
               05  COLUMN 10 PIC X VALUE "B" PRESENT WHEN WS-ON = 1.
           03  LINE PLUS 1 PRESENT WHEN WS-ON = 1.
               05  COLUMN PLUS 1 PIC X(8) VALUE "A".
               05  COLUMN PLUS 1 PIC X(12) VALUE "B".
           03  LINE PLUS 1.
               05  COLUMN PLUS 1 PIC X(8) VALUE "A"
                   PRESENT WHEN WS-ON = 1.
               05  COLUMN PLUS 1 PIC X(12) VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
