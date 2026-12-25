      *>--- conformance-case
      *> id: subtract-from-an-edited-minuend-giving-control
      *> rules: [SR-14.9.44.3-2, 2014-SR-14.9.40.2-2,
      *>    2002-SR-14.8.40.2-2, 1985-SR-VI.6.26.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of subtract-from-an-edited-minuend-giving: the
      *> minuend is numeric, and the numeric-edited item stands after
      *> GIVING. N is 5, so NE shows 5 - 1 = 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBEDM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 5.
       01  NE PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N TO NE.
           SUBTRACT 1 FROM N GIVING NE.
           DISPLAY NE.
           STOP RUN.
