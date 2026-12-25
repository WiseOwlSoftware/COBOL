      *>--- conformance-case
      *> id: pb212-set-numeric-from-literal-control
      *> rules: [SR-14.9.39.3-4, 2014-SR-14.9.35.2-4,
      *>    2002-SR-14.8.35.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb212-set-numeric-from-literal: index-name-2 sends
      *> to the numeric data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3.
           SET N TO IX.
           IF N = 3 DISPLAY "THREE".
           STOP RUN.
