      *>--- conformance-case
      *> id: suite14_boolean_operands_of_each_usage
      *> rules: [2002-GR-8.8.2-7, 2014-GR-8.8.2-7, GR-8.8.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.8.2 GR7 (§2002:8.8.2 GR7, §2023:8.8.2 GR9): "Binary
      *> boolean operations shall be performed without regard for the
      *> usage of the operands." Operands of unequal length are
      *> operated on as though the shorter were extended on the right
      *> with boolean zeros.
      *> D is of usage DISPLAY, B2 and B8 of usage BIT, V of usage
      *> NATIONAL. 1100 B-AND 10101010 is 10000000; 11 B-OR 0110 is
      *> 1110; 0110 B-XOR 1100 is 1010; 0110 B-AND 10101010 is
      *> 00100000. The shorter operand on the right: 10101010 B-XOR 11
      *> is 01101010. Fails there if the left operand alone is
      *> extended, or the shorter one on the left.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCE84DB4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC 1(4) USAGE DISPLAY VALUE B"1100".
       01  B2 PIC 1(2) USAGE BIT VALUE B"11".
       01  B8 PIC 1(8) USAGE BIT VALUE B"10101010".
       01  V PIC 1(4) USAGE NATIONAL VALUE B"0110".
       01  R8 PIC 1(8) USAGE DISPLAY.
       01  R4 PIC 1(4) USAGE BIT.
       01  X8 PIC X(8).
       01  X4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R8 = D B-AND B8
           MOVE R8 TO X8
           DISPLAY X8
           COMPUTE R4 = B2 B-OR V
           MOVE R4 TO X4
           DISPLAY X4
           COMPUTE R4 = V B-XOR D
           MOVE R4 TO X4
           DISPLAY X4
           COMPUTE R8 = V B-AND B8
           MOVE R8 TO X8
           DISPLAY X8
           COMPUTE R8 = B8 B-XOR B2
           MOVE R8 TO X8
           DISPLAY X8
           STOP RUN.
