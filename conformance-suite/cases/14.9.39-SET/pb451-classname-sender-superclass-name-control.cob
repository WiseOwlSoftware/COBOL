      *>--- conformance-case
      *> id: pb451-classname-sender-superclass-name-control
      *> rules: [SR-14.9.39.3-13, 2014-SR-14.9.35.2-13,
      *>    2002-SR-14.8.35.2-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb451-classname-sender-superclass-name: the class
      *> named is the class of the receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451NB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451NBC
           CLASS PB451NBD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF PB451NBD.
       PROCEDURE DIVISION.
       MAIN.
           SET F TO PB451NBD.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451NBC.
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
       END CLASS PB451NBC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451NBD INHERITS FROM PB451NBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451NBC.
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
       END CLASS PB451NBD.
