      *>--- conformance-case
      *> id: 2014-SR-13_18_35_2-4-line-under-line-grandchild-control
      *> rules: [2014-SR-13.18.35.2-4, 2002-SR-13.16.33.2-4,
      *>    SR-13.18.35.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-13_18_35_2-4-line-under-line-grandchild: no entry
      *> above LINE PLUS 1 has a LINE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHAPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       01  W2 PIC 9 VALUE 0.
       01  N PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE.
           03  G0.
               05  G1.
                   07  LINE PLUS 1.
                       09  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
