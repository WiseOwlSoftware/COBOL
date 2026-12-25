      *>--- conformance-case
      *> id: pb451-classname-sender-receiver-without-factory-control
      *> rules: [SR-14.9.39.3-13, 2014-SR-14.9.35.2-13,
      *>    2002-SR-14.8.35.2-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb451-classname-sender-receiver-without-factory: the
      *> receiver is described with the FACTORY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N3C
           CLASS PB451N3D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE FACTORY OF PB451N3C.
       PROCEDURE DIVISION.
       MAIN.
           SET O TO PB451N3C.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451N3.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N3C.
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
       END CLASS PB451N3C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N3D INHERITS FROM PB451N3C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N3C.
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
       END CLASS PB451N3D.
