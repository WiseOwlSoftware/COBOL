      *>--- conformance-case
      *> id: move-zero-to-alphabetic-control
      *> rules: [2002-SR-14.8.24.2-6, 2014-SR-14.9.24.2-6,
      *>    SR-14.9.25.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-zero-to-alphabetic:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVZA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC A(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACE TO A-ITEM.
           DISPLAY "DONE".
           STOP RUN.
