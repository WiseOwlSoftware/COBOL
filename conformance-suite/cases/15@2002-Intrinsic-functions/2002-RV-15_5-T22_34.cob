      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_34
      *> rules: [2002-RV-15.5-T22.34]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 34 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       01 WS-N PIC 9(4) VALUE 1234.
       01 WS-R PIC 9(3).
       01  WS-R-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(WS-A) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION LENGTH(WS-N) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
