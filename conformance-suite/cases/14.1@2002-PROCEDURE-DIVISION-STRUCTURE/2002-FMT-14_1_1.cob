      *>--- conformance-case
      *> id: 2002-FMT-14_1_1
      *> rules: [2002-FMT-14.1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.1 (Procedure division structure). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDSTRUCT.
       PROCEDURE DIVISION.
           DISPLAY "START".
           PERFORM PARA-1.
           DISPLAY "END".
           STOP RUN.
       PARA-1.
           DISPLAY "PARA-1".
