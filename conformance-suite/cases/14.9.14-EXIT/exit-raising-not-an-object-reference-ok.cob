      *>--- conformance-case
      *> id: exit-raising-not-an-object-reference-ok
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-raising-not-an-object-reference:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRNOR-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 E USAGE OBJECT REFERENCE EXCLA-C.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION RAISING EXCLA-C.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
                   E
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRNOR-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLA-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLA-C.
