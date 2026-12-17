      *>--- conformance-case
      *> id: 2002-SR-8_10-p2
      *> rules: [2002-SR-8.10-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 p2 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCTX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EC-SIZE PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY EC-SIZE.
           STOP RUN.
