      *>--- conformance-case
      *> id: 2002-FMT-15_77_1
      *> rules: [2002-FMT-15.77.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.77.1 (TEST-NUMVAL-F function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC X(6) VALUE "1.5E+2".
       01 WS-RES PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-NUMVAL-F ( WS-ARG ) TO WS-RES
           MOVE FUNCTION TEST-NUMVAL-F ("12") TO WS-RES
           DISPLAY "FORM ACCEPTED"
           STOP RUN.
