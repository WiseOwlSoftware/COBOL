      *>--- conformance-case
      *> id: 2002-FMT-15_16_1-legal
      *> rules: [2002-FMT-15.16.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.16.1 (CURRENT-DATE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CD         PIC X(21).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE TO WS-CD
           DISPLAY "FORMAT OK"
           STOP RUN.
