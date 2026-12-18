      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_21-legal
      *> rules: [2002-RV-15.5-T22.21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 21 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ELOCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LOC-N   PIC N(100).
       01  WS-LOC-X   PIC X(400).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO WS-LOC-N
           MOVE FUNCTION DISPLAY-OF
                (FUNCTION EXCEPTION-LOCATION-N) TO WS-LOC-X
           DISPLAY "NATIONAL LOCATION OBTAINED"
           STOP RUN.
