      *>--- conformance-case
      *> id: pb62-subscript-mod-control
      *> rules: [AR-15.3-p6, 2014-AR-15.3-p6, 2002-AR-15.2-p4,
      *>    1989-AR-A.2.2-p4, AR-15.3-14]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of pb62-all-subscript-mod: the subscript is 1. The
      *> remainder of 11 by 5 is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB62MODC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC S9(4) OCCURS 1 TIMES.
       01 B PIC 9 VALUE 5.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE 11 TO E (1).
<<         COMPUTE R = FUNCTION MOD (E (1) B).
           DISPLAY R.
           STOP RUN.
