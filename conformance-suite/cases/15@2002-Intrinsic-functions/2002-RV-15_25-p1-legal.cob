      *>--- conformance-case
      *> id: 2002-RV-15_25-p1-legal
      *> rules: [2002-RV-15.25-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.25 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LOC PIC X(300).
       PROCEDURE DIVISION.
           MOVE SPACES TO WS-LOC
           STRING FUNCTION EXCEPTION-LOCATION DELIMITED BY SIZE
             INTO WS-LOC
           END-STRING
           DISPLAY "STRING OK"
           STOP RUN.
