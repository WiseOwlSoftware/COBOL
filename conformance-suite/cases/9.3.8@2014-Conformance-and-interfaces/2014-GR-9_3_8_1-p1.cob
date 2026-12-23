      *>--- conformance-case
      *> id: 2014-GR-9_3_8_1-p1
      *> rules: [2014-GR-9.3.8.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.8.1 p1 (Conformance and interfaces). A refusal: the
      *> rule forbids line 31 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0867 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBASEI.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       END METHOD M1.
       END INTERFACE IBASEI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IDERI INHERITS IBASEI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IBASEI.
       PROCEDURE DIVISION.
       METHOD-ID. M2.
       PROCEDURE DIVISION.
       END METHOD M2.
       END INTERFACE IDERI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IBASEI
           INTERFACE IDERI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE IBASEI.
       01 D USAGE OBJECT REFERENCE IDERI.
       PROCEDURE DIVISION.
           SET D TO B
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
