      *>--- conformance-case
      *> id: 2014-GR-11_7_3-3
      *> rules: [2014-GR-11.7.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.7.3 GR3 (METHOD-ID paragraph). A refusal: the rule
      *> forbids line 38 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0839 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1733M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM GR1733M.
       IDENTIFICATION DIVISION.
       CLASS-ID. A1733 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY IS FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A1733".
       END METHOD SAY.
       END OBJECT.
       END CLASS A1733.
       IDENTIFICATION DIVISION.
       CLASS-ID. B1733 INHERITS FROM A1733.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A1733.
       END CLASS B1733.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1733 INHERITS FROM B1733.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS B1733.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C1733".
       END METHOD SAY.
       END OBJECT.
       END CLASS C1733.
