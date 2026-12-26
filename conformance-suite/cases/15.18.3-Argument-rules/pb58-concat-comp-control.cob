      *>--- conformance-case
      *> id: pb58-concat-comp-control
      *> rules: [AR-15.18.3-3, AR-15.18.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of pb58-concat-comp: C9 is of usage display, so
      *> its value is the three characters 005.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATCOMPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C9 PIC 9(3) USAGE DISPLAY VALUE 5.
       01 T PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CONCAT("A" C9) TO T
           DISPLAY T
           STOP RUN.
