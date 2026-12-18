      *>--- conformance-case
      *> id: 2002-GR-11_9_3-2
      *> rules: [2002-GR-11.9.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.9.3 GR2 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERB"
           DISPLAY "OUTER DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERA IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       A-PARA.
           DISPLAY "IN INNERA"
           EXIT PROGRAM.
       END PROGRAM INNERA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERB.
       PROCEDURE DIVISION.
       B-PARA.
           DISPLAY "IN INNERB"
           CALL "INNERA"
           DISPLAY "BACK IN INNERB"
           EXIT PROGRAM.
       END PROGRAM INNERB.
       END PROGRAM OUTERP.
