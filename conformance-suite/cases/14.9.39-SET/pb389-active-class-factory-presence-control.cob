      *>--- conformance-case
      *> id: pb389-active-class-factory-presence-control
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb389-active-class-factory-presence: neither item is
      *> described with the FACTORY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N7.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB389N7.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N7C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 RCVF USAGE OBJECT REFERENCE PB389N7C.
       01 A  USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
           SET RCVF TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS PB389N7C.
