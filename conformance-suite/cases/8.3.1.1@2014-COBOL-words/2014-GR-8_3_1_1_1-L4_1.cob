      *>--- conformance-case
      *> id: 2014-GR-8_3_1_1_1-L4_1
      *> rules: [2014-GR-8.3.1.1.1-L4.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1.1 GRL4.1 (COBOL words). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       CLASS-ID. S6GREET INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD Greet.
       END OBJECT.
       END CLASS S6GREET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6UNIV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6GREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE S6GREET.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE S6GREET "NEW" RETURNING G
           SET U TO G
           INVOKE U "gREEt"
           STOP RUN.
       END PROGRAM S6UNIV.
