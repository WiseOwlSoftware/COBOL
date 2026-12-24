      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-3-2
      *> rules: [2002-SR-12.2.7.2-3, 2014-SR-12.3.7.2-3, SR-12.3.8.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-12_2_7_2-3-2-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.2 SR3 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2239 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEM.
       END CLASS ITEM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PBOX USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END CLASS PBOX.
       IDENTIFICATION DIVISION.
       CLASS-ID. POUTER USING U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS U
           CLASS PBOX
           CLASS ITEM
<<         CLASS IBOX EXPANDS PBOX USING ITEM.
       END CLASS POUTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
