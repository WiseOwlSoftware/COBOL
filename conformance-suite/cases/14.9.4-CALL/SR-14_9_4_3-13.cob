      *>--- conformance-case
      *> id: SR-14_9_4_3-13
      *> rules: [SR-14.9.4.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.3 SR13 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           CALL "INNERP" AS NESTED
           DISPLAY "BACK IN OUTER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY "IN INNER"
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
