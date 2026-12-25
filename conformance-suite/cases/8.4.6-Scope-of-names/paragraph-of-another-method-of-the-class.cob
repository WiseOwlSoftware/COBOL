      *>--- conformance-case
      *> id: paragraph-of-another-method-of-the-class
      *> rules: [SR-8.4.6.1-p3, 2014-SR-8.4.5-p4, 2002-SR-8.4.5-p4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: paragraph-of-another-method-of-the-class-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p3 (§2014:8.4.5 p4, §2002:8.4.5 p4): a
      *> paragraph-name "may be referenced only by statements in the
      *> source element in which the user-defined word is declared".
      *> Each method is a source element: P-ONE is a paragraph of ONE,
      *> and the marked PERFORM stands in TWO. Fails if the methods of
      *> a class share one table of procedure-names.
       IDENTIFICATION DIVISION.
       CLASS-ID. PAMCC INHERITS FROM BASE.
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
<<         PERFORM P-ONE.
           GOBACK.
       P-TWO.
           DISPLAY "P-TWO".
       END METHOD TWO.
       END OBJECT.
       END CLASS PAMCC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAMCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PAMCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PAMCC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PAMCC "NEW" RETURNING O.
           INVOKE O "ONE".
           INVOKE O "TWO".
           STOP RUN.
       END PROGRAM PAMCM.
