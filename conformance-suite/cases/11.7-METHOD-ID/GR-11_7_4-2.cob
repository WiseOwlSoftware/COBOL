      *>--- conformance-case
      *> id: GR-11_7_4-2
      *> rules: [GR-11.7.4-2, GR-9.3.9-p2, GR-11.3.1-p1, GR-11.7.1-p1,
      *>    2014-SR-11.7.2-3, 2014-GR-11.7.3-2, FMT-11.7.2, FMT-11.8.2,
      *>    2014-GR-11.3-p1, 2014-GR-11.7-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.7.4 GR2 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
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
           DISPLAY "PARENT".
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
       METHOD-ID. GREET OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "CHILD".
       END METHOD GREET.
       END OBJECT.
       END CLASS CHILDCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTCLS
           CLASS CHILDCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P-OBJ USAGE OBJECT REFERENCE.
       01 C-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE PARENTCLS "NEW" RETURNING P-OBJ
           INVOKE CHILDCLS "NEW" RETURNING C-OBJ
           INVOKE P-OBJ "GREET"
           INVOKE C-OBJ "GREET"
           STOP RUN.
       END PROGRAM MAINPROG.
