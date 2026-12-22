      *>--- conformance-case
      *> id: 2014-SR-11_10_2-3-legal
      *> rules: [2014-SR-11.10.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.10.2 SR3 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19DOUT.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19DMID.
       PROCEDURE DIVISION.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19DLEAF.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S19DLEAF.
       END PROGRAM S19DMID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19DLEAF2.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S19DLEAF2.
       END PROGRAM S19DOUT.
