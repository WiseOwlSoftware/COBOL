      *>--- conformance-case
      *> id: pb929-set-sr10-active-class-sender-not-implementing-control
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb929-set-sr10-active-class-sender-not-implementing:
      *> the objects of the class implement the interface of the
      *> receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9C2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P9C2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OY USAGE OBJECT REFERENCE P9C2C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P9C2C "NEW" RETURNING OY.
           INVOKE OY "MK".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM P9C2.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9C2I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9C2I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P9C2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE P9C2I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS P9C2I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 IR USAGE OBJECT REFERENCE P9C2I.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
           SET IR TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS P9C2C.
