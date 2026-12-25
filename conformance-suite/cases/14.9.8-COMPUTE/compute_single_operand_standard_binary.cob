      *>--- conformance-case
      *> id: compute_single_operand_standard_binary
      *> rules: [GR-14.9.8.4-1, 2014-GR-14.9.7.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-2]
      *> source-format: fixed
      *>---
      *> §2014:14.9.7.3 GR1 (§2023:14.9.8.4 GR1): a) gives a single
      *> fixed-point literal or item its exact value when native,
      *> standard or standard-decimal arithmetic is in effect;
      *> standard-binary is not named, so b) holds: "Otherwise,
      *> arithmetic-expression-1 is evaluated to produce an algebraic
      *> value according to the specifications in 8.8.1".
      *> There "Any operand of an arithmetic expression that is not
      *> already in SBIDI is converted into SBIDI form"
      *> (§2014:8.8.1.4.1 rule 1). The value of 113 bits nearest to
      *> 1.005 is 9.2E-35 below it, so the nearest value with two
      *> decimals is 1.00. The exact value, 1.005, lies halfway, and the
      *> default rounding away from zero gives 1.01. 1.125 is exact in
      *> an SBIDI: halfway, 1.13.
      *> Fails if a single operand is stored as it is written in this
      *> mode too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSOPSB.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9V999 VALUE 1.005.
       01  X PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X ROUNDED = 1.005
           DISPLAY "LITERAL " X
           COMPUTE X ROUNDED = W
           DISPLAY "ITEM    " X
           COMPUTE X ROUNDED = 1.125
           DISPLAY "EXACT   " X
           STOP RUN.
