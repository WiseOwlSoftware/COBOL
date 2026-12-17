      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_27
      *> rules: [2002-RV-15.5-T22.27]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 27 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FRACPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P PIC 9.99.
       01 WS-N PIC -9.99.
       PROCEDURE DIVISION.
           MOVE FUNCTION FRACTION-PART(3.75) TO WS-P
           DISPLAY WS-P
           MOVE FUNCTION FRACTION-PART(-3.75) TO WS-N
           DISPLAY WS-N
           STOP RUN.
