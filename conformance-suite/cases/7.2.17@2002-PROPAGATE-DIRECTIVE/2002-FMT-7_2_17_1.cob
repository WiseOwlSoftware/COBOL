      *>--- conformance-case
      *> id: 2002-FMT-7_2_17_1
      *> rules: [2002-FMT-7.2.17.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.17.1 (PROPAGATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>PROPAGATE ON
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
           ADD 5 TO WS-NUM
           DISPLAY "PROPAGATE OK"
           DISPLAY WS-NUM
           STOP RUN.
