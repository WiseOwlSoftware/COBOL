      *>--- conformance-case
      *> id: GR-11_10_4-2
      *> rules: [GR-11.10.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.10.4 GR2 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           CALL "SIBA"
           DISPLAY "OUTER DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBA.
       PROCEDURE DIVISION.
           DISPLAY "IN SIBA"
           CALL "SIBB"
           DISPLAY "BACK IN SIBA"
           GOBACK.
       END PROGRAM SIBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBB IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           DISPLAY "IN SIBB"
           GOBACK.
       END PROGRAM SIBB.
       END PROGRAM OUTERP.
