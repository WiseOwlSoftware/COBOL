      *>--- conformance-case
      *> id: set-interface-from-universal-object-reference-control
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-interface-from-universal-object-reference: the
      *> sender is described with the interface of the receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIUN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE SETIUNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RI USAGE OBJECT REFERENCE SETIUNI.
       01  RZ USAGE OBJECT REFERENCE SETIUNI.
       PROCEDURE DIVISION.
       MAIN-P.
           SET RI TO RZ.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SETIUN.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SETIUNI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE SETIUNI.
