      *>--- conformance-case
      *> id: pb456-set-object-sender-numeric-receiver-control
      *> rules: [SR-14.9.39.3-8, 2014-SR-14.9.35.2-8,
      *>    2002-SR-14.8.35.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb456-set-object-sender-numeric-receiver:
      *> identifier-3 is an item of class object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB456N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 N4 PIC 9(4).
       01 U2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET U2 TO U
           DISPLAY "DONE"
           STOP RUN.
