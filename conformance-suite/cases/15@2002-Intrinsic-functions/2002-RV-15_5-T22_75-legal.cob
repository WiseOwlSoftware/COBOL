      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_75-legal
      *> rules: [2002-RV-15.5-T22.75]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 75 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PART    PIC X(8).
       01  WS-WHOLE   PIC X(30).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION WHEN-COMPILED (1:8) TO WS-PART
           MOVE FUNCTION WHEN-COMPILED TO WS-WHOLE
           IF WS-PART = WS-WHOLE (1:8)
               DISPLAY "ANUM REFMOD OK"
           ELSE
               DISPLAY "ANUM REFMOD FAILED"
           END-IF
           STOP RUN.
