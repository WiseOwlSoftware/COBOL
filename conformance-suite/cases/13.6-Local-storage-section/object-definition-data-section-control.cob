      *>--- conformance-case
      *> id: object-definition-data-section-control
      *> rules: [2002-SR-13.5.2-1, 2014-SR-13.6.2-1, SR-13.6.3-1,
      *>    2002-SR-13.6.2-1, 2014-SR-13.7.2-1, SR-13.7.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1251-object-local-storage and
      *> pb1251-object-linkage: the same program and class with a
      *> working-storage section in an instance definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSWSO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM DSWSO.
       IDENTIFICATION DIVISION.
       CLASS-ID. DSWSOK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
<<     WORKING-STORAGE SECTION.
       01 L1 PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD M1.
       END OBJECT.
       END CLASS DSWSOK.
