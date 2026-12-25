      *>--- conformance-case
      *> id: pb569-picture-comma-not-last-control
      *> rules: [SR-13.18.40.3-7, 2014-SR-13.18.40.2-7,
      *>    2002-SR-13.16.38.2-8, 2014-SR-8.3.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb569-picture-comma-not-last: the USAGE clause
      *> stands before the PICTURE clause, whose last symbol, the comma,
      *> is followed by the separator period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB569N1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 USAGE DISPLAY PIC 999,.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO W1.
           DISPLAY "[" W1 "]".
           STOP RUN.
