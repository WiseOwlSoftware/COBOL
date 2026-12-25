      *>--- conformance-case
      *> id: object-view-of-super
      *> rules: [2002-SR-8.4.2.5.2-1, 2014-SR-8.4.2.5.2-1,
      *>    SR-8.4.3.5.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: object-view-of-super-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVSUPER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVSUPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OVSUPC.
       PROCEDURE DIVISION.
           INVOKE OVSUPC "NEW" RETURNING O.
           INVOKE O "GOSUP".
           STOP RUN.
       END PROGRAM OVSUPER.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVSUPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GOSUP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
<<         SET U TO SUPER AS UNIVERSAL.
           DISPLAY "IN".
       END METHOD GOSUP.
       END OBJECT.
       END CLASS OVSUPC.
