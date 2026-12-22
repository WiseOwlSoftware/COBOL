      *>--- conformance-case
      *> id: 2014-SR-11_6_2-5
      *> rules: [2014-SR-11.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.6.2 SR5 (INTERFACE-ID paragraph). A refusal: the rule
      *> forbids line 28 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2762 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. VI1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
       END METHOD TAKE.
       END INTERFACE VI1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. VI2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
       END METHOD TAKE.
       END INTERFACE VI2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. VI3 INHERITS FROM VI1 VI2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE VI1
           INTERFACE VI2.
       END INTERFACE VI3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R18M.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM R18M.
