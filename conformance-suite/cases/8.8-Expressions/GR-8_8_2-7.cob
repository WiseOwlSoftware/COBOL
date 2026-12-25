      *>--- conformance-case
      *> id: GR-8_8_2-7
      *> rules: [GR-8.8.2-7, GR-8.7.2-T2.1, SR-8.8.2-p1, SR-8.8.2-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 GR7: parentheses first, then B-NOT, B-AND, B-XOR
      *> and B-OR, and from left to right at one level. X is 1100, Y
      *> 1010, Z 0110: Y B-AND Z is 0010, so lines 1 and 2 are 1110
      *> (from left to right 0110); Y B-XOR Z is 1100, so line 3 is
      *> 1100 (from left to right 1000); B-NOT X is 0011, so line 4 is
      *> 0010 (B-NOT last: 0111); the parentheses of line 5 give 0110.
      *> In line 6 the innermost parentheses come first: X B-OR Y is
      *> 1110 and X B-XOR 1111 is 0011, B-AND gives 0010, and B-NOT of
      *> that is 1101.
      *> Fails if an operation is done in another order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 1(4) USAGE DISPLAY VALUE B"1100".
       01 Y PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01 Z PIC 1(4) USAGE DISPLAY VALUE B"0110".
       01 R PIC 1(4) USAGE DISPLAY.
       01 RX PIC X(4).
       PROCEDURE DIVISION.
           COMPUTE R = X B-OR Y B-AND Z
           MOVE R TO RX
           DISPLAY RX
           COMPUTE R = X B-XOR Y B-AND Z
           MOVE R TO RX
           DISPLAY RX
           COMPUTE R = X B-OR Y B-XOR Z
           MOVE R TO RX
           DISPLAY RX
           COMPUTE R = B-NOT X B-AND Y
           MOVE R TO RX
           DISPLAY RX
           COMPUTE R = (X B-OR Y) B-AND Z
           MOVE R TO RX
           DISPLAY RX
           COMPUTE R = B-NOT ((X B-OR Y) B-AND (X B-XOR B"1111"))
           MOVE R TO RX
           DISPLAY RX
           STOP RUN.
