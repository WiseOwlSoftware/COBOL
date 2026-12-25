      *>--- conformance-case
      *> id: paragraph-of-another-method-of-the-class-control
      *> rules: [SR-8.4.6.1-p3, 2014-SR-8.4.5-p4, 2002-SR-8.4.5-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> paragraph-of-another-method-of-the-class:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PAMKC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ONE.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM P-ONE.
           GOBACK.
       P-ONE.
           DISPLAY "P-ONE".
       END METHOD ONE.
       METHOD-ID. TWO.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM P-TWO.
           GOBACK.
       P-TWO.
           DISPLAY "P-TWO".
       END METHOD TWO.
       END OBJECT.
       END CLASS PAMKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAMKM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PAMKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PAMKC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PAMKC "NEW" RETURNING O.
           INVOKE O "ONE".
           INVOKE O "TWO".
           STOP RUN.
       END PROGRAM PAMKM.
