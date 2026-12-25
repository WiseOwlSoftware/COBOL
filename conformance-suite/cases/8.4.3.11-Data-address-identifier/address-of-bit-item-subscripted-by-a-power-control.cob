      *>--- conformance-case
      *> id: address-of-bit-item-subscripted-by-a-power-control
      *> rules: [2002-SR-8.4.2.11.2-3, 2014-SR-8.4.2.11.2-4,
      *>    SR-8.4.3.11.3-4, SR-8.4.3.11.3-6, 2014-SR-8.4.2.11.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of address-of-bit-item-subscripted-by-a-power: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRBITP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 B16 PIC 1(16) USAGE BIT.
       01 BT.
          05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF BX(1 * 1).
           DISPLAY "OK".
           STOP RUN.
