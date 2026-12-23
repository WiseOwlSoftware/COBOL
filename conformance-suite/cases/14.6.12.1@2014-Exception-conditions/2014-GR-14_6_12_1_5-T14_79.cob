      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_79
      *> rules: [2014-GR-14.6.12.1.5-T14.79]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 79 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RAISING CHECKING ON
       >>TURN EC-USER-UNDECL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NS-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-RAISING.
       NS-PARA.
           DISPLAY "NOT-SPECIFIED".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           CALL "SUBP".
           DISPLAY "AFTER CALL".
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       US-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-UNDECL.
       US-PARA.
           DISPLAY "IN HANDLER".
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-PARA.
           DISPLAY "IN SUB".
           RAISE EXCEPTION EC-USER-UNDECL.
           DISPLAY "NOT REACHED".
           GOBACK.
       END PROGRAM SUBP.
