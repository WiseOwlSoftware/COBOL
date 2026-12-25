      *>--- conformance-case
      *> id: pb389-only-receiver-self-sender-control
      *> rules: [SR-8.4.3.8.3-7, SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb389-only-receiver-self-sender: the receiver is
      *> described without the ONLY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N8.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB389N8.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N8C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 CO USAGE OBJECT REFERENCE PB389N8C.
       PROCEDURE DIVISION.
       MAIN.
           SET CO TO SELF.
       END METHOD MK.
       END OBJECT.
       END CLASS PB389N8C.
