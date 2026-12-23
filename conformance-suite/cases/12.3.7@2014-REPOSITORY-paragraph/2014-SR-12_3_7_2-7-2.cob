      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-7-2
      *> rules: [2014-SR-12.3.7.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR7 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 27 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2240 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEMC.
       END CLASS ITEMC.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ITEMI.
       END INTERFACE ITEMI.
       IDENTIFICATION DIVISION.
       CLASS-ID. PBOX USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END CLASS PBOX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PIF USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE T.
       END INTERFACE PIF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021R4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PIF
           INTERFACE J EXPANDS PIF USING ITEMI.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021R4.
