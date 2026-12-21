      *>--- conformance-case
      *> id: GR-8_4_3_8_4-2
      *> rules: [GR-8.4.3.8.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.8.4 GR2 (SELF and SUPER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BASE1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RUN1.
       PROCEDURE DIVISION.
           INVOKE SELF "NAME1"
           GOBACK.
       END METHOD RUN1.
       METHOD-ID. NAME1.
       PROCEDURE DIVISION.
           DISPLAY "BASE1"
           GOBACK.
       END METHOD NAME1.
       END OBJECT.
       END CLASS BASE1.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUB1 INHERITS FROM BASE1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE1.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NAME1 OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "SUB1"
           GOBACK.
       END METHOD NAME1.
       END OBJECT.
       END CLASS SUB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELFTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE1
           CLASS SUB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ1 USAGE OBJECT REFERENCE.
       01 OBJ2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE SUB1 "NEW" RETURNING OBJ1
           INVOKE OBJ1 "RUN1"
           INVOKE BASE1 "NEW" RETURNING OBJ2
           INVOKE OBJ2 "RUN1"
           STOP RUN.
       END PROGRAM SELFTEST.
