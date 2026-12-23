      *>--- conformance-case
      *> id: 2002-RV-15_39-p2-2
      *> rules: [2002-RV-15.39-p2, 2014-RV-15.46-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.39 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           PERFORM FUNCTION LENGTH(X) TIMES
              ADD 1 TO N
           END-PERFORM
           DISPLAY N
           STOP RUN.
