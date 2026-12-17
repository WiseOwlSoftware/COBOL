      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2-p2
      *> rules: [2002-SR-8.3.1.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2 p2 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QMIX.
       PROCEDURE DIVISION.
           DISPLAY "ABC".
           DISPLAY 'DEF'.
           STOP RUN.
