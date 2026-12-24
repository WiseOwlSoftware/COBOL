      *>--- conformance-case
      *> id: 2014-SR-13_18_39_2-6-legal
      *> rules: [2014-SR-13.18.39.2-6]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.39.2 SR6 (PAGE clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3540.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "RF3540.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  CK PIC X VALUE "A".
       01  LC PIC Z9.
       01  PC PIC Z9.
       REPORT SECTION.
       RD  RP PAGE LIMIT 4 HEADING 4 FIRST DETAIL 4
           LAST CH 4 LAST DETAIL 4 FOOTING 4.
       01  DL TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPF.
           INITIATE RP.
           GENERATE DL.
           MOVE LINE-COUNTER TO LC.
           MOVE PAGE-COUNTER TO PC.
           DISPLAY "DE " PC "/" LC.
           TERMINATE RP.
           MOVE LINE-COUNTER TO LC.
           MOVE PAGE-COUNTER TO PC.
           DISPLAY "END " PC "/" LC.
           CLOSE RPF.
           STOP RUN.
