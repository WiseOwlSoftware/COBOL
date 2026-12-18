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
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: In 2002, may PROCEDURE DIVISION
      *> RAISING and GOBACK RAISING name the level-2 EC-USER, or only
      *> level-3 EC-USER names? If only level-3, how is such a name
      *> formed or declared (e.g. EC-USER-xxx)? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USER-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER.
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
       PROCEDURE DIVISION RAISING EC-USER.
       SUB-PARA.
           DISPLAY "IN SUB"
           GOBACK RAISING EC-USER.
       END PROGRAM SUBPROG.
