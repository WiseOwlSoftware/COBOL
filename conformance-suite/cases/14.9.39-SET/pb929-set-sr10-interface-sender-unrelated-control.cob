      *>--- conformance-case
      *> id: pb929-set-sr10-interface-sender-unrelated-control
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb929-set-sr10-interface-sender-unrelated: the
      *> sending object reference is described with the interface of the
      *> receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9A1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P9A1I
           INTERFACE P9A1Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RI USAGE OBJECT REFERENCE P9A1I.
       01 RZ USAGE OBJECT REFERENCE P9A1I.
       PROCEDURE DIVISION.
       MAIN.
           SET RI TO RZ.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM P9A1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9A1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9A1I.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9A1Z.
       PROCEDURE DIVISION.
       METHOD-ID. ZING.
       PROCEDURE DIVISION.
       END METHOD ZING.
       END INTERFACE P9A1Z.
