      *>--- conformance-case
      *> id: 2002-SR-11_9_2-6
      *> rules: [2002-SR-11.9.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.9.2 SR6 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERP"
           DISPLAY "OUTER DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP RECURSIVE.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "INNER RECURSIVE"
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
