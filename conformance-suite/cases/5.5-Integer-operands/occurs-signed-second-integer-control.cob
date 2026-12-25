      *>--- conformance-case
      *> id: occurs-signed-second-integer-control
      *> rules: [SR-5.5-1, 2014-SR-5.5-1, 1985-SR-III.2-p142,
      *>    2002-SR-5.4-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of occurs-signed-second-integer: the same program
      *> with an unsigned integer-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSGN2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 T.
           05 E PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1).
           MOVE "B" TO E (2).
           DISPLAY T.
           STOP RUN.
