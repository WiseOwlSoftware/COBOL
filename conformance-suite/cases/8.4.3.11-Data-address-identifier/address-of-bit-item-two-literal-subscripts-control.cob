      *>--- conformance-case
      *> id: address-of-bit-item-two-literal-subscripts-control
      *> rules: [2002-SR-8.4.2.11.2-3, 2014-SR-8.4.2.11.2-4,
      *>    SR-8.4.3.11.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of address-of-bit-item-second-subscript-a-name
      *> and of
      *> address-of-bit-item-subscripted-by-a-literal-plus-a-name:
      *> the same table with literals only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 BT.
          05 R OCCURS 2.
             10 BX PIC 1(8) USAGE BIT OCCURS 3.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF BX(2, 3).
           SET P TO ADDRESS OF BX(1 + 1, 1).
           DISPLAY "OK".
           STOP RUN.
