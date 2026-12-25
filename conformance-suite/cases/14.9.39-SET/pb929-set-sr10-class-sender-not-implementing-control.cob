      *>--- conformance-case
      *> id: pb929-set-sr10-class-sender-not-implementing-control
      *> rules: [SR-14.9.39.3-10, GR-9.3.8.2.1-p1,
      *>    2014-SR-14.9.35.2-10, 2014-GR-13.18.60.3-21,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb929-set-sr10-class-sender-not-implementing: the
      *> objects of the class implement the interface of the receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9B2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P9B2C
           INTERFACE P9B2I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RI USAGE OBJECT REFERENCE P9B2I.
       01 OX USAGE OBJECT REFERENCE P9B2C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P9B2C "NEW" RETURNING OX.
           SET RI TO OX.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM P9B2.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9B2I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9B2I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P9B2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE P9B2I.
       OBJECT. IMPLEMENTS P9B2I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS P9B2C.
