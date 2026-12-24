      *>--- conformance-case
      *> id: constants_among_the_report_groups
      *> rules: [2002-FMT-13.7.1, 2002-SR-13.16.58.2-6]
      *> accept: [2002]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.7.1: a report description entry is followed by
      *> constant entries and report group description entries in
      *> any order. The constants are the width of the item (3),
      *> the line step (2) and, after the first group, the text of
      *> the second.
      *> §2002:13.16.58.2 SR6: a report group item may have the
      *> usage DISPLAY or NATIONAL. The first group has one item of
      *> each; the second a USAGE DISPLAY for its group.
      *> What is printed for the national item is not read here.
      *> The line counter shows that the groups are those
      *> described: 0 after INITIATE, 2 and 4 after the two
      *> GENERATE of the detail, 5 after that of the other.
      *> Fails if a constant or a usage is refused, or if the
      *> entries after a constant are lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "RSECT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  P REPORT IS R.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       01  W PIC X(3) VALUE "ABC".
       01  N PIC N(3) VALUE N"DEF".
       REPORT SECTION.
       RD  R.
       01  WID CONSTANT AS 3.
       01  STEP-1 CONSTANT AS 2.
       01  D1 TYPE DETAIL.
           05  LINE PLUS STEP-1.
               10  COLUMN 1 PIC X(WID) USAGE DISPLAY SOURCE W.
               10  COLUMN 10 PIC N(WID) USAGE NATIONAL SOURCE N.
       01  TXT CONSTANT AS "SECOND".
       01  D2 TYPE DETAIL USAGE IS DISPLAY.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(6) VALUE TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P
           INITIATE R
           PERFORM SHOW-LINE
           GENERATE D1
           PERFORM SHOW-LINE
           GENERATE D1
           PERFORM SHOW-LINE
           GENERATE D2
           PERFORM SHOW-LINE
           TERMINATE R
           CLOSE P
           STOP RUN.
       SHOW-LINE.
           MOVE LINE-COUNTER TO E
           DISPLAY "LINE " E.
