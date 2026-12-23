      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_77-2
      *> rules: [2002-RV-15.5-T22.77, 2014-RV-15.6-T22.88,
      *>    2014-RV-15.73-T1.1, 2014-RV-15.90-T1.1, 2014-RV-15.53-T1.1,
      *>    2014-RV-15.55-T1.1, 2014-RV-15.59-T1.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 77 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(3) VALUE "ABC".
       01 WS-B PIC A(3) VALUE "DEF".
       01 WS-N PIC 9(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE (WS-A) TO WS-N
           MOVE FUNCTION LOWER-CASE (WS-A) TO WS-N
           MOVE FUNCTION REVERSE (WS-A) TO WS-N
           MOVE FUNCTION MAX (WS-A WS-B) TO WS-N
           MOVE FUNCTION MIN (WS-A WS-B) TO WS-N
           DISPLAY "OK"
           STOP RUN.
