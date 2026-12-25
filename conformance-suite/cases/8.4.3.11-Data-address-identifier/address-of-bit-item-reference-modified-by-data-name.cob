      *>--- conformance-case
      *> id: address-of-bit-item-reference-modified-by-data-name
      *> rules: [2002-SR-8.4.2.11.2-3, 2014-SR-8.4.2.11.2-4,
      *>    SR-8.4.3.11.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: address-of-bit-item-reference-modified-by-data-name-control
      *>---
      *> §2023:8.4.3.11.3 SR4 a): "subscripting and reference
      *> modification in identifier-1 consist of only fixed-point
      *> numeric literals or arithmetic expressions in which all
      *> operands are fixed-point numeric literals and the
      *> exponentiation operator is not specified". The marked line
      *> modifies the bit item by a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRBITR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 B16 PIC 1(16) USAGE BIT.
       01 BT.
          05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF B16(I:8).
           DISPLAY "OK".
           STOP RUN.
