      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_23-legal
      *> rules: [2002-RV-15.5-T22.23, 2014-RV-15.6-T22.24]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 23 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSTAT.
       >>TURN EC-SIZE CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A     PIC 9 VALUE 5.
       01  WS-B     PIC 9 VALUE 0.
       01  WS-C     PIC 9 VALUE 0.
       01  WS-STAT  PIC X(31) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE WS-A BY WS-B GIVING WS-C
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-DIVIDE
           MOVE FUNCTION EXCEPTION-STATUS TO WS-STAT
           IF WS-STAT = "EC-SIZE-ZERO-DIVIDE"
               DISPLAY "EC-SIZE-ZERO-DIVIDE"
           ELSE
               DISPLAY "OTHER"
           END-IF
           STOP RUN.
