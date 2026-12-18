      *>--- conformance-case
      *> id: 2002-GR-8_3_1_3-p1
      *> rules: [2002-GR-8.3.1.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.3 p1 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N     PIC 99 VALUE 7.
       01 WS-E     PIC $99.
       01 WS-A     PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           DISPLAY WS-A
           STOP RUN.
