      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-5
      *> rules: [2002-SR-14.8.22.2-5, 2014-SR-14.9.22.2-5,
      *>    SR-14.9.23.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_22_2-5-control
      *>---
      *> §2002:14.8.22.2 SR5 (INVOKE statement). A refusal: the rule
      *> forbids line 24 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0828 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P1.
           DISPLAY "OK".
       END METHOD M1.
       END FACTORY.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 42.
       PROCEDURE DIVISION.
<<         INVOKE C1 "M1" USING BY VALUE X.
           STOP RUN.
       END PROGRAM P.
