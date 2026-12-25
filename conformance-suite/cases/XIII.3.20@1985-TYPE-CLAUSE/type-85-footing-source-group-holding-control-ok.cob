      *>--- conformance-case
      *> id: type-85-footing-source-group-holding-control-ok
      *> rules: [1985-SR-XIII.3.20.3-5]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of type-85-footing-source-group-holding-control:
      *> the same program with the violation removed.
      *> SR5 names control footings, page headings, page footings and
      *> report footings: the detail prints the group that holds the
      *> control item and a part of the item, and the control heading a
      *> redefinition of it. Fails if the rule is applied to a detail
      *> or a control heading too.
      *> The report footing prints the control item itself: "In page
      *> heading and page footing report groups, SOURCE clauses and USE
      *> statements must not reference control data-names" does not name
      *> it. Fails if that sentence is applied to a report footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYGRP-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "TYGRP-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-CTL.
           05  WS-KEY.
               10  WS-KEY-A PIC X VALUE "A".
               10  WS-KEY-B PIC X VALUE "B".
           05  WS-KEY-X REDEFINES WS-KEY PIC XX.
       66  WS-REN RENAMES WS-KEY-A.
       01  WS-OTHER PIC XX VALUE "OK".
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 16 FOOTING 18.
       01  PHG TYPE IS PAGE HEADING.
           05  LINE 1.
               10  COLUMN 1 PIC XX SOURCE WS-OTHER.
       01  CHG TYPE IS CONTROL HEADING WS-KEY.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC XX SOURCE WS-KEY-X.
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "LINE".
               10  COLUMN 6 PIC XX SOURCE WS-CTL.
               10  COLUMN 9 PIC X SOURCE WS-KEY-A.
       01  CFG TYPE IS CONTROL FOOTING WS-KEY.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC XX SOURCE WS-OTHER.
       01  PFG TYPE IS PAGE FOOTING.
           05  LINE 19.
               10  COLUMN 1 PIC XX SOURCE WS-OTHER.
       01  RFG TYPE IS REPORT FOOTING.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC XX SOURCE WS-OTHER.
               10  COLUMN 4 PIC XX SOURCE WS-KEY.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
