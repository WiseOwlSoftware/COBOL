      *>--- conformance-case
      *> id: occurs-integer-floating-literal-control
      *> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of occurs-integer-floating-literal: the same
      *> program with the fixed-point integer literal 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1).
           MOVE "B" TO E (2).
           DISPLAY T.
           STOP RUN.
