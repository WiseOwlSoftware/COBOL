      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_76-legal
      *> rules: [2002-RV-15.5-T22.76]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 76 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTOYYYY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-YY PIC 99.
       PROCEDURE DIVISION.
           COMPUTE WS-YY =
               FUNCTION MOD (FUNCTION YEAR-TO-YYYY (4, 50, 1995), 100)
           DISPLAY WS-YY
           COMPUTE WS-YY =
               FUNCTION MOD (FUNCTION YEAR-TO-YYYY (60, 50, 1995), 100)
           DISPLAY WS-YY
           STOP RUN.
