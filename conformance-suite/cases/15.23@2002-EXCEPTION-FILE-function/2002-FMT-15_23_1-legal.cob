      *>--- conformance-case
      *> id: 2002-FMT-15_23_1-legal
      *> rules: [2002-FMT-15.23.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.23.1 (EXCEPTION-FILE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFILE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION EXCEPTION-FILE TO WS-X
           DISPLAY "OK"
           STOP RUN.
