      *>--- conformance-case
      *> id: exit-raising-universal-reference-ok
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-raising-universal-reference:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRUNI-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 U USAGE OBJECT REFERENCE EXCLA-C.
       PROCEDURE DIVISION RAISING EXCLA-C.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 U
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRUNI-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLA-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLA-C.
