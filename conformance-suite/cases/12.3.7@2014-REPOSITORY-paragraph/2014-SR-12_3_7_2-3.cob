      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-3
      *> rules: [2014-SR-12.3.7.2-3, SR-12.3.8.3-3, 2002-SR-12.2.7.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_3_7_2-3-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR3 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2239 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEM.
       END CLASS ITEM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PIF USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE PIF.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. POUTER USING U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS U
           INTERFACE PIF
           CLASS ITEM
<<         INTERFACE IOUT EXPANDS PIF USING ITEM.
       END INTERFACE POUTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP1.
