*>--- conformance-case
*> id: gr_8_8_2_7_shift_precedence
*> rules: [GR-8.8.2-7]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> 8.8.2 GR7 b): "The precedence of boolean shift operations ... is the same as that of the preceding operation, if any. If the
      *> boolean shift operation is not preceded by another operation, the precedence of that operation is the same as B-AND."
      *> GR7 c): operations of the same precedence go from left to right.
      *>  1  (A B-OR B) shifted.    2  B B-AND C first, then the shift with the precedence of B-AND, then B-OR.
      *>  3  (A B-XOR B) shifted.    4  (B-NOT A) shifted.    5, 6  the shift first, with the precedence of B-AND.
      *>  8  A B-AND B, then B-XOR C, then the shift.    9  two shifts after B-OR.    11, 12  with B-NOT.    13  parentheses.
      *>  14, 15  the same expression in a condition and in EVALUATE.
      *>  16, 17  the circular shifts after B-OR: 1011 shifted is 0111 and 1101; the shift first gives 1111 and 1001.
*> Fails if a shift has the precedence of B-AND after another operation, or always the highest or the lowest one.
IDENTIFICATION DIVISION.
PROGRAM-ID. GR8827SP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 1(4) VALUE B"1001".
01 B PIC 1(4) VALUE B"0011".
01 C PIC 1(4) VALUE B"0101".
01 R PIC 1(4).
01 RX PIC X(4).
PROCEDURE DIVISION.
 COMPUTE R = A B-OR B B-SHIFT-L 1 MOVE R TO RX DISPLAY "1 " RX
 COMPUTE R = A B-OR B B-AND C B-SHIFT-L 1 MOVE R TO RX DISPLAY "2 " RX
 COMPUTE R = A B-XOR B B-SHIFT-L 1 MOVE R TO RX DISPLAY "3 " RX
 COMPUTE R = B-NOT A B-SHIFT-L 1 MOVE R TO RX DISPLAY "4 " RX
 COMPUTE R = A B-SHIFT-L 1 B-AND B MOVE R TO RX DISPLAY "5 " RX
 COMPUTE R = A B-SHIFT-L 1 B-OR B B-AND C MOVE R TO RX DISPLAY "6 " RX
 COMPUTE R = A B-AND B B-XOR C B-SHIFT-R 1 MOVE R TO RX DISPLAY "8 " RX
 COMPUTE R = A B-OR B B-SHIFT-L 1 B-SHIFT-R 2 MOVE R TO RX DISPLAY "9 " RX
 COMPUTE R = B-NOT A B-AND B B-SHIFT-L 1 MOVE R TO RX DISPLAY "11 " RX
 COMPUTE R = A B-AND B-NOT B B-SHIFT-L 1 MOVE R TO RX DISPLAY "12 " RX
 COMPUTE R = A B-OR (B B-SHIFT-L 1) MOVE R TO RX DISPLAY "13 " RX
 IF A B-OR B B-SHIFT-L 1 = B"0110" DISPLAY "14 OK" ELSE DISPLAY "14 BAD" END-IF
 EVALUATE A B-XOR B B-SHIFT-L 1 WHEN B"0100" DISPLAY "15 OK" WHEN OTHER DISPLAY "15 BAD" END-EVALUATE
 COMPUTE R = A B-OR B B-SHIFT-LC 1 MOVE R TO RX DISPLAY "16 " RX
 COMPUTE R = A B-OR B B-SHIFT-RC 1 MOVE R TO RX DISPLAY "17 " RX
 STOP RUN.
