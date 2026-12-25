      *>--- conformance-case
      *> id: pb212-set-index-data-from-literal-control
      *> rules: [SR-14.9.39.3-3, 2014-SR-14.9.35.2-3,
      *>    2002-SR-14.8.35.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb212-set-index-data-from-literal: no arithmetic
      *> expression is sent to the index data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 IXD USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123" TO T.
           SET IX TO 3.
           SET IXD TO IX.
           SET IX TO IXD.
           IF K (IX) = 3 DISPLAY "THREE".
           STOP RUN.
