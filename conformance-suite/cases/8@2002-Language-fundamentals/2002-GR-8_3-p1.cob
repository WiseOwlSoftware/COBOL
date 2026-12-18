      *>--- conformance-case
      *> id: 2002-GR-8_3-p1
      *> rules: [2002-GR-8.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3 p1 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEXDEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       PROCEDURE DIVISION.
           MOVE   1   TO   A   B.
           ADD 2 TO A.
           DISPLAY A B.
           DISPLAY "MOVE 1 TO A".
           STOP RUN.
