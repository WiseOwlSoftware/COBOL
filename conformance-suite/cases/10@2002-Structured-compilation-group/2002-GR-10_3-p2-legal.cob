      *>--- conformance-case
      *> id: 2002-GR-10_3-p2-legal
      *> rules: [2002-GR-10.3-p2, 2014-GR-10.3-p1, 2014-GR-10.4-p2,
      *>    2002-GR-10.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:10.3 p2 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACCT INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY GREET".
       END METHOD GREET.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "INSTANCE GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS ACCT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE ACCT.
       PROCEDURE DIVISION.
           INVOKE ACCT "GREET"
           INVOKE ACCT "NEW" RETURNING OBJ
           INVOKE OBJ "GREET"
           STOP RUN.
       END PROGRAM MAINPROG.
