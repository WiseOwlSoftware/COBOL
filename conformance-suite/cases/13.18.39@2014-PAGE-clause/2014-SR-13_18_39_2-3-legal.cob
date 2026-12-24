      *>--- conformance-case
      *> id: 2014-SR-13_18_39_2-3-legal
      *> rules: [2014-SR-13.18.39.2-3]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.39.2 SR3 (PAGE clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PG2CTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PG2CTL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT 9 HEADING 1 FIRST DETAIL 4
           LAST CH 4 LAST DETAIL 4 FOOTING 4.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPF.
           INITIATE RP.
           GENERATE DL.
           DISPLAY "OK".
           TERMINATE RP.
           CLOSE RPF.
           STOP RUN.
