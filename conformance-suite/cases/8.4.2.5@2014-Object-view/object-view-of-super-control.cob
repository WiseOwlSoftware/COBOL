      *>--- conformance-case
      *> id: object-view-of-super-control
      *> rules: [2002-SR-8.4.2.5.2-1, 2014-SR-8.4.2.5.2-1,
      *>    SR-8.4.3.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> object-view-of-super:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVSUPER-C.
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
       END PROGRAM OVSUPER-C.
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
           SET U TO SELF AS UNIVERSAL.
           DISPLAY "IN".
       END METHOD GOSUP.
       END OBJECT.
       END CLASS OVSUPC.
