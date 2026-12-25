      *>--- conformance-case
      *> id: super-in-a-relation-condition-control
      *> rules: [2002-SR-8.4.2.8.2-3, 2014-SR-8.4.2.8.2-3,
      *>    SR-8.4.3.8.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of super-in-a-relation-condition: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPREL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET O TO SELF.
           IF O = SELF
               DISPLAY "SAME"
           END-IF.
       END METHOD M.
       END OBJECT.
       END CLASS SUPREL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPRELM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE SUPREL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE SUPREL "NEW" RETURNING R.
           INVOKE R "M".
           STOP RUN.
       END PROGRAM SUPRELM-C.
