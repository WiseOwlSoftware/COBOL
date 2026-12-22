      *>--- conformance-case
      *> id: 2014-SR-11_10_2-6
      *> rules: [2014-SR-11.10.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.10.2 SR6 (PROGRAM-ID paragraph). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2755 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19IOUT IS INITIAL.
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
