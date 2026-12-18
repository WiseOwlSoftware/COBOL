      *>--- conformance-case
      *> id: 2002-GR-14_7-p1-legal
      *> rules: [2002-GR-14.7-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7 p1 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRIPLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-IN  PIC 9(4).
       01 LK-OUT PIC 9(4).
       PROCEDURE DIVISION USING LK-IN RETURNING LK-OUT.
           COMPUTE LK-OUT = LK-IN * 3
           GOBACK.
       END FUNCTION TRIPLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRIPLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 14.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION TRIPLER (WS-N) TO WS-R
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM MAINP.
