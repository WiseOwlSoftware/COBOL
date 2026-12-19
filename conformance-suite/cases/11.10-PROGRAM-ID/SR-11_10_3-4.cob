      *>--- conformance-case
      *> id: SR-11_10_3-4
      *> rules: [SR-11.10.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.10.3 SR4 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
           CALL "INNER2"
           DISPLAY "OUTER DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1 IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           DISPLAY "INNER1 CALLED"
           GOBACK.
       END PROGRAM INNER1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER2.
       PROCEDURE DIVISION.
           DISPLAY "INNER2 START"
           CALL "INNER1"
           GOBACK.
       END PROGRAM INNER2.
       END PROGRAM OUTER.
