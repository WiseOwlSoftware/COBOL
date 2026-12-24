      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_93
      *> rules: [2002-GR-14.5.12.1.5-T14.93]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 93 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SCREEN-FIELD-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSFO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC X(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START"
           MOVE FUNCTION EXCEPTION-STATUS TO WS-STAT
           IF WS-STAT = SPACES
              DISPLAY "NO EXCEPTION RAISED"
           ELSE
              DISPLAY "UNEXPECTED EXCEPTION"
           END-IF
           DISPLAY "END"
           STOP RUN.
