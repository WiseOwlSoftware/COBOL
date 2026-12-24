      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_1-1-2
      *> rules: [2002-GR-14.5.12.1.1-1, 2014-GR-14.6.12.1.1-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.1 GR1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DGBMAIN.
       PROCEDURE DIVISION.
           DISPLAY "MAIN START"
           CALL "DGBSUB"
           DISPLAY "MAIN CONTINUES"
           STOP RUN.
       END PROGRAM DGBMAIN.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DGBSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D-PARA.
           DISPLAY "IN DECL"
           GOBACK.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PARA.
           DISPLAY "SUB START"
           DIVIDE D INTO 5 GIVING Q
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM DGBSUB.
