      *>--- conformance-case
      *> id: suite14_dynamic_length_one_symbol
      *> rules: [SR-13.18.19.3-1, 2014-SR-13.18.19.2-1,
      *>    GR-8.5.1.10.1-p1, 2014-GR-8.5.1.7-p1, 2014-GR-13.18.19.3-1,
      *>    GR-13.18.19.4-1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.18.19.2 SR1: "The character-string specified in that
      *> PICTURE clause shall be one instance of the picture symbol 'N',
      *> or 'X'."
      *> The PICTURE clause of a dynamic-length elementary item has one
      *> symbol X or one symbol N, and the item takes the length of what
      *> is moved to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1ET09S4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       01 D2 PIC N DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO D
           DISPLAY D "."
           MOVE "A" TO D
           DISPLAY D "."
           MOVE N"XY" TO D2
           IF D2 = N"XY" DISPLAY "NATIONAL" END-IF
           STOP RUN.
