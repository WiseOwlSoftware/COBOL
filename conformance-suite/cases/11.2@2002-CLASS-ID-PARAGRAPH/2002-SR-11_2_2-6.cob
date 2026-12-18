      *>--- conformance-case
      *> id: 2002-SR-11_2_2-6
      *> rules: [2002-SR-11.2.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR6 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET IS FINAL.
       PROCEDURE DIVISION.
           DISPLAY "GREET FROM A"
           EXIT METHOD.
       END METHOD GREET.
       END OBJECT.
       END CLASS A.
       IDENTIFICATION DIVISION.
       CLASS-ID. B INHERITS FROM A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A.
       END CLASS B.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A.
       END CLASS C.
       IDENTIFICATION DIVISION.
       CLASS-ID. D INHERITS FROM B C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS B
           CLASS C.
       END CLASS D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE D.
       PROCEDURE DIVISION.
           INVOKE D "NEW" RETURNING OBJ
           INVOKE OBJ "GREET"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
