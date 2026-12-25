      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_3
      *> rules: [2002-GR-14.5.12.1.5-T14.3, 2014-GR-14.6.12.1.5-T14.3,
      *>    GR-14.6.13.1.6-T13.3]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 3 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9 VALUE -1.
       01 WS-R PIC S9V99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       ARG-ERR-PARA.
           DISPLAY "ARG ERROR".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION SQRT(WS-N).
           DISPLAY "NO ERROR".
           STOP RUN.
