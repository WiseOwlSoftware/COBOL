      *>--- conformance-case
      *> id: 2014-GR-13_18_39_3-1
      *> rules: [2014-GR-13.18.39.3-1, 2014-GR-13.18.39.3-2, 2014-GR-13.18.39.3-4,
      *>    2014-FMT-13.18.35.1]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.39.3 GR1; §2014:13.18.39.3 GR2; §2014:13.18.39.3
      *> GR4 (PAGE clause). An output test: the program must translate
      *> and run at 2014 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> inventory-2014 r12 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3538.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "RF3538.TXT".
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
       01  TYPE RH.
           02  LINE 4.
               03  COLUMN 1 PIC X VALUE "A".
       01  TYPE CH CK.
           02  LINE 8.
               03  COLUMN 1 PIC X VALUE "A".
       01  DL TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
       01  TYPE CF CK.
           02  LINE 12.
               03  COLUMN 1 PIC X VALUE "A".
       01  TYPE PF.
           02  LINE 13.
               03  COLUMN 1 PIC X VALUE "A".
       01  TYPE RF.
           02  LINE 2 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "A".
           02  LINE 20.
               03  COLUMN 1 PIC X VALUE "B".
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
