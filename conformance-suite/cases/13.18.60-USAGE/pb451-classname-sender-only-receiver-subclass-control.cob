      *>--- conformance-case
      *> id: pb451-classname-sender-only-receiver-subclass-control
      *> rules: [GR-13.18.60.4-22, SR-14.9.39.3-13,
      *>    2014-SR-14.9.35.2-13, 2014-GR-13.18.60.3-21,
      *>    2002-GR-13.16.58.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb451-classname-sender-only-receiver-subclass:
      *> object-class-name-1 is the class that the receiver names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N2C
           CLASS PB451N2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF PB451N2C ONLY.
       PROCEDURE DIVISION.
       MAIN.
           SET F TO PB451N2C.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N2C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-C".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451N2C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N2D INHERITS FROM PB451N2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N2C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-D".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451N2D.
