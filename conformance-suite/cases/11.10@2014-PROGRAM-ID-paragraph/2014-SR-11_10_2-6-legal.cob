      *>--- conformance-case
      *> id: 2014-SR-11_10_2-6-legal
      *> rules: [2014-SR-11.10.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.10.2 SR6 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19IOUT.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19IMID.
       PROCEDURE DIVISION.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19ILEAF IS RECURSIVE.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S19ILEAF.
       END PROGRAM S19IMID.
       END PROGRAM S19IOUT.
