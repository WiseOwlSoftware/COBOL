      *>--- conformance-case
      *> id: address-of-bit-item-that-begins-at-the-second-bit
      *> rules: [2002-SR-8.4.2.11.2-3, 2014-SR-8.4.2.11.2-4,
      *>    SR-8.4.3.11.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    address-of-bit-item-reference-modified-by-data-name-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.11.2 SR3, §2014:8.4.2.11.2 SR4 and
      *> §2023:8.4.3.11.3 SR4: for a bit data item "subscripting and
      *> reference modification in identifier-1 consist of only
      *> fixed-point numeric literals or arithmetic expressions in
      *> which all operands are fixed-point numeric literals and the
      *> exponentiation operator is not specified", and "it is aligned
      *> on a byte boundary".
      *> Every operand is a literal, but the item begins at the second
      *> bit of a byte. A compiler that looks at the alignment of B16
      *> itself fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRBITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 B16 PIC 1(16) USAGE BIT.
       01 BT.
          05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF B16(2:8).
           DISPLAY "OK".
           STOP RUN.
