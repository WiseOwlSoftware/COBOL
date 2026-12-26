      *>--- conformance-case
      *> id: in-arithmetic-range-of-a-numeric-edited-item-control
      *> rules: [2014-SR-8.8.4.1.3.2-6, SR-8.8.4.4.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> in-arithmetic-range-of-a-numeric-edited-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSINED-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC ZZ9 VALUE "123".
       01  N PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N IS IN-ARITHMETIC-RANGE DISPLAY "T" END-IF
           STOP RUN.
