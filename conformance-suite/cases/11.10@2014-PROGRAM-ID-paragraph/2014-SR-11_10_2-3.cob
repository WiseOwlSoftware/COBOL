      *>--- conformance-case
      *> id: 2014-SR-11_10_2-3
      *> rules: [2014-SR-11.10.2-3, 2014-SR-8.4.5.2-p1,
      *>    2002-SR-11.9.2-3, SR-11.10.3-3, 2002-SR-8.4.5.2-p1,
      *>    SR-8.4.6.3-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_10_2-3-control
      *> source-format: fixed
      *>---
      *> §2014:11.10.2 SR3 (PROGRAM-ID paragraph). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2214 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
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
<<     PROGRAM-ID. S19DLEAF.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S19DLEAF.
       END PROGRAM S19DOUT.
