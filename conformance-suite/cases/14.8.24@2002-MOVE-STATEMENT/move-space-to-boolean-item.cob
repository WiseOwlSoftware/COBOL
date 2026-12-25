      *>--- conformance-case
      *> id: move-space-to-boolean-item
      *> rules: [2002-SR-14.8.24.2-7, 2014-SR-14.9.24.2-7,
      *>    SR-14.9.25.3-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-space-to-boolean-item-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE SPACE TO B-ITEM.
           DISPLAY "DONE".
           STOP RUN.
