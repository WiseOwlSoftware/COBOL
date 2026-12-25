      *>--- conformance-case
      *> id: invoke-argument-count-more-than-formals-control
      *> rules: [SR-14.8.2.1-p1, 2014-SR-14.8.1-p1, 2002-SR-14.7.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of invoke-argument-count-more-than-formals: the INVOKE
      *> passes one argument.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVMANYK.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION USING X.
           DISPLAY X.
       END METHOD M1.
       END FACTORY.
       END CLASS INVMANYK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVMANY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVMANYK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           INVOKE INVMANYK "M1" USING A.
           STOP RUN.
       END PROGRAM INVMANY.
