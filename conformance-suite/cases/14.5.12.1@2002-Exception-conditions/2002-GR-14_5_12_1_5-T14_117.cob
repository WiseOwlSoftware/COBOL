      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_117
      *> rules: [2002-GR-14.5.12.1.5-T14.117,
      *>    2014-GR-14.6.12.1.5-T14.128]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 117 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECUSER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USER-EXC SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER.
       USER-EXC-PARA.
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           RAISE EXCEPTION EC-USER-ONE
           DISPLAY "AFTER"
           STOP RUN.
