      *>--- conformance-case
      *> id: pb5640-address-of-bit-refmod-data-length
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
      *> The leftmost position is a literal and the length a data-name.
      *> A compiler that looks at the leftmost position alone, as the
      *> CALL statement of 2023 asks, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRBITL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 B16 PIC 1(16) USAGE BIT.
       01 BT.
          05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF B16(1:I).
           DISPLAY "OK".
           STOP RUN.
