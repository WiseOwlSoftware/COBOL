      *>--- conformance-case
      *> id: picture-edited-sender-with-p-to-an-edited-receiver
      *> rules: [2002-GR-13.16.38.3-13, 2014-GR-13.18.40.3-13,
      *>    GR-13.18.40.4-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR13 (the symbol P): each P stands for a digit
      *> position that is considered to contain zero when the algebraic
      *> value of the item is used, and the de-editing of a
      *> numeric-edited sender uses it (§2002:14.8.24.3).
      *> E has the three characters 123 for the value 12300. The
      *> numeric-edited receiver F takes that value. A compiler that
      *> moves the characters alone gives 123.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPEDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9PP.
       01  F PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12300 TO E
           MOVE E TO F
           DISPLAY "[" E "] [" F "]"
           STOP RUN.
