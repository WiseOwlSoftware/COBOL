      *>--- conformance-case
      *> id: pb212-set-receiver-noninteger-control
      *> rules: [SR-14.9.39.3-1, 2014-SR-14.9.35.2-1,
      *>    2002-SR-14.8.35.2-1, 1985-SR-VI.6.23.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb212-set-receiver-noninteger: identifier-1 is an
      *> integer data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2.
           SET R TO IX.
           IF R = 2 DISPLAY "TWO".
           STOP RUN.
