      *>--- conformance-case
      *> id: 2002-SR-7_1-p4
      *> rules: [2002-SR-7.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1 p4 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLTEST.
       PROCEDURE DIVISION.
           REPLACE ==SHOW-IT== BY ==DISPLAY==.
       MAIN-PARA.
           SHOW-IT "BEFORE-REPLACE-INVALID".
           SHOW-IT "OK".
           STOP RUN.
