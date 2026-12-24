      *>--- conformance-case
      *> id: 2014-GR-13_18_33_3-3
      *> rules: [2014-GR-13.18.33.3-3]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.33.3 GR3 (Level-number). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L3RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "l3r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 5.
       01  E1 PIC ZZ9.
       01  E2 PIC ZZ9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-A.
       01  DE1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  CF1 TYPE CF WS-A LINE PLUS 1.
           02  SUM-A COLUMN 1 PIC 999 SUM WS-A.
       01  CF2 TYPE CF FINAL LINE PLUS 1.
           02  SUM-B COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DE1
           MOVE 7 TO WS-A
           GENERATE DE1
           MOVE SUM-A TO E1
           MOVE SUM-B TO E2
           DISPLAY E1 " " E2
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
