      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p1
      *> rules: [2002-SR-8.4.5.3-p1, SR-8.4.6.4-p1, GR-8.3.2.2.17-p1,
      *>    2014-SR-8.4.5.3-p1, 2002-GR-12.2.7.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}, why: "the class BAR is defined in the group, and no REPOSITORY paragraph names it"}
      *> control: 2002-SR-8_4_5_3-p1-control
      *>---
      *> §2002:8.4.5.3 p1 (Scope of names). A refusal: the rule forbids
      *> line 15 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0813 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. FOO.
       END CLASS FOO.
       IDENTIFICATION DIVISION.
       CLASS-ID. BAR.
       END CLASS BAR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FOO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X USAGE OBJECT REFERENCE BAR.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM MAIN.
