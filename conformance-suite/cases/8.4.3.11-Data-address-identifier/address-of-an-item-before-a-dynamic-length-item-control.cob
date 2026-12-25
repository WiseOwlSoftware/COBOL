      *>--- conformance-case
      *> id: address-of-an-item-before-a-dynamic-length-item-control
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of
      *> address-of-an-item-before-a-dynamic-length-item: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDYNB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DR.
          05 D0 PIC X(4) VALUE "ABCD".
          05 D1 PIC X DYNAMIC LENGTH.
       01 FR.
          05 F0 PIC X(4) VALUE "EFGH".
          05 F1 PIC X.
       01 B PIC X(4) BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF F0
           SET ADDRESS OF B TO P
           DISPLAY B
           STOP RUN.
       END PROGRAM ADDYNB-C.
