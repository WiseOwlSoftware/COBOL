      *>--- conformance-case
      *> id: 2014-GR-9_3_8_1_2-3-4
      *> rules: [2014-GR-9.3.8.1.2-3, 2014-GR-9.3.5.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.8.1.2 GR3 (Conformance for object orientation). A
      *> refusal: the rule forbids line 32 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL0829 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 repair-r2 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS "en-US".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $Z9.99 LOCALE IS LA SIZE IS 8.
       PROCEDURE DIVISION USING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS BA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SB INHERITS FROM BA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS "en-US".
       REPOSITORY.
           CLASS BA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $Z9.99 LOCALE IS LA SIZE IS 9.
       PROCEDURE DIVISION USING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SB.
