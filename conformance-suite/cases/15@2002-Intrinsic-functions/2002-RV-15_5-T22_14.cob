      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_14
      *> rules: [2002-RV-15.5-T22.14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 14 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-JUL PIC 9(7).
       01  WS-JUL-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-JUL = FUNCTION DAY-OF-INTEGER(1)
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           COMPUTE WS-JUL = FUNCTION DAY-OF-INTEGER(60)
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           COMPUTE WS-JUL = FUNCTION DAY-OF-INTEGER(365)
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           COMPUTE WS-JUL = FUNCTION DAY-OF-INTEGER(366)
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           STOP RUN.
