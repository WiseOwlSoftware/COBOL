      *>--- conformance-case
      *> id: pb456-set-object-ref-numeric-sender-control
      *> rules: [SR-14.9.39.3-9, 2014-SR-14.9.35.2-9,
      *>    2002-SR-14.8.35.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb456-set-object-ref-numeric-sender: the sender is
      *> an object reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB456N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 U2 USAGE OBJECT REFERENCE.
       01 N4 PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET U TO U2
           DISPLAY "DONE"
           STOP RUN.
