      *>--- conformance-case
      *> id: item_quotient_control
      *> rules: [AR-15.3-6, 2014-AR-15.3-5, 2002-AR-15.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb5832-item-quotient: the product of two integer
      *> items always results in an integer value. 14 modulo 3 is 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5832IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9 VALUE 7.
       01  B  PIC 9 VALUE 2.
       01  R  PIC 9(8).
       01  E  PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED = FUNCTION MOD (A * B, 3).
           MOVE R TO E.
           DISPLAY E.
           STOP RUN.
