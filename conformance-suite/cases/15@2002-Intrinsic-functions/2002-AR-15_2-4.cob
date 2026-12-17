      *>--- conformance-case
      *> id: 2002-AR-15_2-4
      *> rules: [2002-AR-15.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 AR4 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH(IX) > 0
               DISPLAY "POSITIVE"
           ELSE
               DISPLAY "ZERO"
           END-IF
           STOP RUN.
