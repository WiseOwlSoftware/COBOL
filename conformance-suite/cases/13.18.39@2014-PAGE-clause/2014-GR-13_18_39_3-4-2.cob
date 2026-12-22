      *>--- conformance-case
      *> id: 2014-GR-13_18_39_3-4-2
      *> rules: [2014-GR-13.18.39.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.39.3 GR4 (PAGE clause). A refusal: the rule forbids
      *> line 21 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2199 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3537.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "RF3537.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  CK PIC X VALUE "A".
       01  LC PIC Z9.
       01  PC PIC Z9.
       REPORT SECTION.
       RD  RP CONTROL IS CK
           PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 5
           LAST CONTROL HEADING 8 LAST DETAIL 10 FOOTING 12.
       01  TYPE RH NEXT GROUP NEXT PAGE.
           02  LINE 20.
               03  COLUMN 1 PIC X VALUE "A".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "B".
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
