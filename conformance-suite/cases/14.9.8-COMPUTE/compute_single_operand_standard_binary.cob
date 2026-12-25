      *>--- conformance-case
      *> id: compute_single_operand_standard_binary
      *> rules: [GR-14.9.8.4-1, 2014-GR-14.9.7.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-2]
      *> source-format: fixed
      *>---
      *> §2023:14.9.8.4 GR1 a) gives the exact value of a single
      *> operand for native and standard-decimal arithmetic only. For
      *> standard-binary arithmetic GR1 b) holds: "Otherwise,
      *> arithmetic-expression-1 is evaluated to produce an algebraic
      *> value according to the specifications in 8.8.1, Arithmetic
      *> expressions." There an operand is converted to a
      *> standard-binary intermediate data item (§2023:8.8.1.4.2),
      *> which has 113 bits.
      *> 0.7 has no exact binary form. The nearest value of 113 bits
      *> lies below it, by less than 10 to the power of -34. Cut off
      *> at 31 digits it is 0.6 and thirty nines. 0.5 is exact.
      *> Fails if a single operand is taken with its exact value in
      *> this mode too: X and LIT then show 0.7 and thirty zeros.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPSGLBIN.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC V9 VALUE .7.
       01 H PIC V9 VALUE .5.
       01 R PIC V9(31).
       01 E PIC .9(31).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = X
           MOVE R TO E
           DISPLAY "X   " E
           COMPUTE R = .7
           MOVE R TO E
           DISPLAY "LIT " E
           COMPUTE R = H
           MOVE R TO E
           DISPLAY "H   " E
           STOP RUN.
