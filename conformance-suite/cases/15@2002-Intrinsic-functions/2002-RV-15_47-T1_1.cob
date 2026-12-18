      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_1
      *> rules: [2002-RV-15.47-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXALPH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(5) VALUE "apple".
       01 WS-B PIC A(5) VALUE "berry".
       01 WS-R PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(WS-A WS-B) TO WS-R
           DISPLAY WS-R
           DISPLAY FUNCTION MAX(WS-B WS-A)
           STOP RUN.
