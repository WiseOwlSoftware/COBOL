      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_70-2
      *> rules: [2002-GR-14.5.12.1.5-T14.70, 2014-GR-14.6.12.1.5-T14.81,
      *>    GR-14.6.13.1.6-T13.106]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 70 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RAISING-NOT-SPECIFIED CHECKING ON
       >>TURN EC-USER-UNDECL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NS-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-RAISING-NOT-SPECIFIED.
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
