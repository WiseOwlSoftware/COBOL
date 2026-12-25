      *>--- conformance-case
      *> id: pb157-compute-all-literal-ok
      *> rules: [2002-SR-14.8.7.2-3, 2014-SR-14.9.7.2-3, SR-14.9.8.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb157-compute-all-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB157N1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE B = B"1111"
           IF B = B"1111" DISPLAY "ONES" END-IF
           STOP RUN.
