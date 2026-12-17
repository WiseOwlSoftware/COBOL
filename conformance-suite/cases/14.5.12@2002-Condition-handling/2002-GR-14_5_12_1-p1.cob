      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p1
      *> rules: [2002-GR-14.5.12.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1 p1 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCINIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "CLEARED"
           ELSE
               DISPLAY "SET"
           END-IF
           STOP RUN.
