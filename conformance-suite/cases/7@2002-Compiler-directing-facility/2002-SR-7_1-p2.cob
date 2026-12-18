      *>--- conformance-case
      *> id: 2002-SR-7_1-p2
      *> rules: [2002-SR-7.1-p2]
      *> accept: [2002]
      *> files: [CDFLIT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1 p2 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDF02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CDFLIT.
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY "C*>D"
           STOP RUN.
