      *>--- conformance-case
      *> id: SR-11_10_3-3
      *> rules: [SR-11.10.3-3, SR-10.2-p3, GR-10.4-p1, GR-10.4-p3,
      *>    GR-10.3-p1, FMT-10.6.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:11.10.3 SR3 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNERA"
           CALL "INNERB"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERA.
       PROCEDURE DIVISION.
           DISPLAY "IN INNERA"
           CALL "INNERC"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERC.
       PROCEDURE DIVISION.
           DISPLAY "IN INNERC"
           GOBACK.
       END PROGRAM INNERC.
       END PROGRAM INNERA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERB.
       PROCEDURE DIVISION.
           DISPLAY "IN INNERB"
           GOBACK.
       END PROGRAM INNERB.
       END PROGRAM OUTERP.
