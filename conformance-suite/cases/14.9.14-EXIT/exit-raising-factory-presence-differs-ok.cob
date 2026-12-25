      *>--- conformance-case
      *> id: exit-raising-factory-presence-differs-ok
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-raising-factory-presence-differs:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRFPD-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 F USAGE OBJECT REFERENCE FACTORY OF EXCLA-C.
       PROCEDURE DIVISION RAISING FACTORY OF EXCLA-C.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
                   F
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRFPD-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLA-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLA-C.
