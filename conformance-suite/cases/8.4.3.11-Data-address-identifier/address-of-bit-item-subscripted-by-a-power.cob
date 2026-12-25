      *>--- conformance-case
      *> id: address-of-bit-item-subscripted-by-a-power
      *> rules: [2002-SR-8.4.2.11.2-3, 2014-SR-8.4.2.11.2-4,
      *>    SR-8.4.3.11.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: address-of-bit-item-subscripted-by-a-power-control
      *>---
      *> §2023:8.4.3.11.3 SR4 a): "subscripting and reference
      *> modification in identifier-1 consist of only fixed-point
      *> numeric literals or arithmetic expressions in which all
      *> operands are fixed-point numeric literals and the
      *> exponentiation operator is not specified". The subscript on the
      *> marked line is a power.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRBITP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 B16 PIC 1(16) USAGE BIT.
       01 BT.
          05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF BX(1 ** 1).
           DISPLAY "OK".
           STOP RUN.
