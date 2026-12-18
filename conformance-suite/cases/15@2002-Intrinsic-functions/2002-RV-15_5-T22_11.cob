      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_11
      *> rules: [2002-RV-15.5-T22.11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 11 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(8) VALUE "ZZZZZZZZ".
       01 WS-Y PIC X(4) VALUE "ZZZZ".
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE TO WS-D
           MOVE FUNCTION CURRENT-DATE (1:4) TO WS-Y
           IF WS-D NOT = "ZZZZZZZZ"
               DISPLAY "MOVED"
           ELSE
               DISPLAY "NOT MOVED"
           END-IF
           IF WS-Y IS NUMERIC
               DISPLAY "YEAR DIGITS"
           ELSE
               DISPLAY "NO YEAR"
           END-IF
           STOP RUN.
