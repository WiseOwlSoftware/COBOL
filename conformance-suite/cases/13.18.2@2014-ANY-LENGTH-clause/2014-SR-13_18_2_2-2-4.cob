      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-2-4
      *> rules: [2014-SR-13.18.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.2.2 SR2 (ANY LENGTH clause). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1542 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
      * 2014 13.18.2.2 SR2: ANY LENGTH in a set property method.
      * Refused.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY P1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           EXIT METHOD.
       END METHOD.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAIN.
       PROCEDURE DIVISION.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM ALMAIN.
