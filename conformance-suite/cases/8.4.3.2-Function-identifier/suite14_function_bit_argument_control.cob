      *>--- conformance-case
      *> id: suite14_function_bit_argument_control
      *> rules: [2014-SR-8.4.2.2.2-14, SR-8.4.3.2.3-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of the suite14-function-bit tests and of
      *> suite14-function-pointer-bit-subscript. §2014:8.4.2.2.2 SR14
      *> (§2023:8.4.3.2.3 SR14): a bit data item is an argument whose
      *> formal parameter is passed by reference, its subscripts are
      *> fixed-point literals or expressions of them without
      *> exponentiation, and it is aligned on a byte boundary.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW98EC148.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FW98EC148.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW98DSP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8).
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FW98DSP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W98EC148.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FW98EC148
           FUNCTION FW98DSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  B2 PIC 1(8) USAGE BIT OCCURS 4 TIMES.
       01  FP USAGE FUNCTION-POINTER TO FW98EC148.
       01  I PIC 9 VALUE 2.
       01  R PIC X(8).
       01  D16 PIC 1(16) VALUE B"1111000010100011".
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION FW98EC148
           MOVE B"00000001" TO B2 (1)
           MOVE B"00000010" TO B2 (I)
           MOVE B"00000011" TO B2 (3)
           MOVE B"00000100" TO B2 (4)
           MOVE FW98EC148 (B2 (1 + 1)) TO R
           DISPLAY R
           MOVE FP (B2 (2 * 2 - 1)) TO R
           DISPLAY R
           MOVE FW98DSP (D16 (I:8)) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM W98EC148.
