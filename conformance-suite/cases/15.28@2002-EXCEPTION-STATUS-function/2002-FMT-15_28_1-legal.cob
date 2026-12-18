      *>--- conformance-case
      *> id: 2002-FMT-15_28_1-legal
      *> rules: [2002-FMT-15.28.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.28.1 (EXCEPTION-STATUS function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC X(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-STAT
           DISPLAY "FORMAT ACCEPTED"
           STOP RUN.
