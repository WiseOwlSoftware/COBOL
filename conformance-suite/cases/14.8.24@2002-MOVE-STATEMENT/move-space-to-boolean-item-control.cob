      *>--- conformance-case
      *> id: move-space-to-boolean-item-control
      *> rules: [2002-SR-14.8.24.2-7, 2014-SR-14.9.24.2-7,
      *>    SR-14.9.25.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-space-to-boolean-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO B-ITEM.
           DISPLAY "DONE".
           STOP RUN.
