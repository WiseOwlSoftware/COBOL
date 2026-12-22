      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-3-2
      *> rules: [2014-SR-13.18.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.2.2 SR3 (ANY LENGTH clause). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5979 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
      * SR3: method, ANY LENGTH subject not in the header.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAIN.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM ALMAIN.
