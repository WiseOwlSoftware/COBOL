      *>--- conformance-case
      *> id: GR-14_9_42_4-6
      *> rules: [GR-14.9.42.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.42.4 GR6 (STOP statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPTST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE STOP"
           PERFORM P1
           DISPLAY "AFTER PERFORM"
           STOP RUN.
       P1.
           DISPLAY "IN P1"
           STOP RUN.
           DISPLAY "AFTER STOP IN P1".
       END PROGRAM STOPTST.
