      *>--- conformance-case
      *> id: pb8137-status-packed-not-integer-control
      *> rules: [SR-14.9.42.3-2, 2014-SR-14.9.38.2-2,
      *>    2002-SR-14.8.38.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> Control of pb8137-status-packed-not-integer: identifier-1 is an
      *> integer data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8137N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SV PIC 99 PACKED-DECIMAL VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN WITH NORMAL STATUS SV.
