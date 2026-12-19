      *>--- conformance-case
      *> id: SR-8_4_3_8_3-3
      *> rules: [SR-8.4.3.8.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.8.3 SR3 (SELF and SUPER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENTC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "PARENT GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS PARENTC.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDC INHERITS PARENTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "CHILD GREET"
           INVOKE SUPER "GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS CHILDC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CHILDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CHILDC.
       PROCEDURE DIVISION.
           INVOKE CHILDC "NEW" RETURNING OBJ
           INVOKE OBJ "GREET"
           STOP RUN.
       END PROGRAM MAINP.
