      *>--- conformance-case
      *> id: factory-definition-data-section-control
      *> rules: [2002-SR-13.5.2-1, 2014-SR-13.6.2-1, SR-13.6.3-1,
      *>    2002-SR-13.6.2-1, 2014-SR-13.7.2-1, SR-13.7.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1251-factory-local-storage and
      *> pb1251-factory-linkage: the same program and class with a
      *> working-storage section in a factory definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSWSF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM DSWSF.
       IDENTIFICATION DIVISION.
       CLASS-ID. DSWSFK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
<<     WORKING-STORAGE SECTION.
       01 L1 PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD M1.
       END FACTORY.
       END CLASS DSWSFK.
