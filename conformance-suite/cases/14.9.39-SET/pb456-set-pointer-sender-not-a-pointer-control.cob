      *>--- conformance-case
      *> id: pb456-set-pointer-sender-not-a-pointer-control
      *> rules: [SR-14.9.39.3-17, 2014-SR-14.9.35.2-17,
      *>    2002-SR-14.8.35.2-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb456-set-pointer-sender-not-a-pointer: identifier-6
      *> is a data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB456N11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 N4 PIC 9(4).
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO P2
           DISPLAY "DONE"
           STOP RUN.
