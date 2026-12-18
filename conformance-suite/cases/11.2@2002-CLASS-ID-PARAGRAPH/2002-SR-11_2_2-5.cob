      *>--- conformance-case
      *> id: 2002-SR-11_2_2-5
      *> rules: [2002-SR-11.2.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR5 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENTCLS INHERITS FROM BASE.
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
       END CLASS PARENTCLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDCLS INHERITS FROM PARENTCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTCLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OWN.
       PROCEDURE DIVISION.
           DISPLAY "CHILD OWN".
       END METHOD OWN.
       END OBJECT.
       END CLASS CHILDCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CHILDCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CHILDCLS.
       PROCEDURE DIVISION.
           INVOKE CHILDCLS "NEW" RETURNING OBJ
           INVOKE OBJ "GREET"
           INVOKE OBJ "OWN"
           STOP RUN.
       END PROGRAM MAINPROG.
