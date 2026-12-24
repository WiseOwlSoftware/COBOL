      *>--- conformance-case
      *> id: GR-14_6_13_1_5-L2_3
      *> rules: [GR-14.6.13.1.5-L2.3]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.5 GRL2.3 (Exception conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUBPROG"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM MAINPROG.
       >>TURN EC-SIZE CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "BEFORE"
           COMPUTE X = 5 + 7
           DISPLAY "AFTER"
           GOBACK.
       END PROGRAM SUBPROG.
