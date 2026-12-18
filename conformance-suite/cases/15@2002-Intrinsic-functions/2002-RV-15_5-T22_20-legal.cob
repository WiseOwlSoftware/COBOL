      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_20-legal
      *> rules: [2002-RV-15.5-T22.20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 20 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LOC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION EXCEPTION-LOCATION TO WS-LOC
           IF FUNCTION EXCEPTION-LOCATION =
              FUNCTION EXCEPTION-LOCATION
               DISPLAY "LOC SAME"
           ELSE
               DISPLAY "LOC DIFF"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
