      *>--- conformance-case
      *> id: exit-raising-interface-not-conforming-ok
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-raising-interface-not-conforming:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRINC-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE EXIFA
           INTERFACE EXIFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 F USAGE OBJECT REFERENCE EXIFA.
       PROCEDURE DIVISION RAISING EXIFA.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 F
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRINC-C.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. EXIFA.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE EXIFA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. EXIFB.
       END INTERFACE EXIFB.
