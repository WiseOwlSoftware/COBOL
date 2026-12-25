      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-4
      *> rules: [2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4, SR-12.3.8.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_3_7_2-4-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR4 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 28 of the program below, and WiseOwl refuses it at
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
           CLASS T.
       END INTERFACE PIF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PBOX
           INTERFACE ITEMI
<<         CLASS B EXPANDS PBOX USING ITEMC.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021R.
