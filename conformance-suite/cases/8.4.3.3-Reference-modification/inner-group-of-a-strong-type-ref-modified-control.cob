      *>--- conformance-case
      *> id: inner-group-of-a-strong-type-ref-modified-control
      *> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1,
      *>    2002-SR-8.4.2.3.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of inner-group-of-a-strong-type-ref-modified: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INGSTRGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 SX PIC X(2).
          05 SG.
             10 SA PIC X(4).
       01 S1 TYPE TS.
       01 R PIC X(2) VALUE "--".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO SA OF S1.
           MOVE SA OF S1 (1:2) TO R.
           DISPLAY R.
           STOP RUN.
