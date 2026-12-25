      *>--- conformance-case
      *> id: goback-raising-superclass-of-the-raising-class-control
      *> rules: [SR-14.9.18.3-4, 2014-SR-14.9.17.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> goback-raising-superclass-of-the-raising-class:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. GBSUKA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS GBSUKA.
       IDENTIFICATION DIVISION.
       CLASS-ID. GBSUKB INHERITS FROM GBSUKA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GBSUKA.
       END CLASS GBSUKB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBSUKM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GBSUKA
           CLASS GBSUKB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 O USAGE OBJECT REFERENCE GBSUKA.
       01 P USAGE OBJECT REFERENCE GBSUKB.
       PROCEDURE DIVISION RAISING GBSUKB.
       MAIN-P.
           IF W = "Y"
               GOBACK
                   RAISING
                   P
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM GBSUKM.
