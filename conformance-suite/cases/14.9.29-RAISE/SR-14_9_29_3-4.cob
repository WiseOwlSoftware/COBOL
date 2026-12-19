      *>--- conformance-case
      *> id: SR-14_9_29_3-4
      *> rules: [SR-14.9.29.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.29.3 SR4 (RAISE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISEPF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "BEFORE"
               RAISE EXCEPTION EC-SIZE-OVERFLOW
               DISPLAY "AFTER"
           WHEN EXCEPTION EC-SIZE-OVERFLOW
               DISPLAY "CAUGHT"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
