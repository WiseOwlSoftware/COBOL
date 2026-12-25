      *>--- conformance-case
      *> id: move-zero-to-alphabetic
      *> rules: [2002-SR-14.8.24.2-6, 2014-SR-14.9.24.2-6,
      *>    SR-14.9.25.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-zero-to-alphabetic-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVZA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC A(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE ZERO TO A-ITEM.
           DISPLAY "DONE".
           STOP RUN.
