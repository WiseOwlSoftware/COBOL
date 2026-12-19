      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_70
      *> rules: [2002-GR-14.5.12.1.5-T14.70]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 70 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: GOBACK RAISING takes EXCEPTION exception-name;
      *> RAISING EC-USER without EXCEPTION names an undefined
      *> identifier, and the header's RAISING allows only level-3
      *> EC-USER names; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       >>TURN EC-USER-DEMO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USER-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-DEMO.
       USER-HANDLER-PARA.
           DISPLAY "HANDLED".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUBPROG"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION RAISING EC-USER-DEMO.
       SUB-PARA.
           DISPLAY "IN SUB"
           GOBACK RAISING EXCEPTION EC-USER-DEMO.
       END PROGRAM SUBPROG.
