*>--- conformance-case
*> id: gr_8_8_2_9_unequal_lengths
*> rules: [GR-8.8.2-9, 2014-GR-8.8.2-7, 2002-GR-8.8.2-7]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> 2023:8.8.2 GR9 (2014 and 2002:8.8.2 GR7): when the operands of a boolean operation differ in length, the shorter is
      *> extended on the right with boolean zeros; the usage of the operands does not matter (bit, national, a bit group, a
      *> literal, ALL). In line 9 ALL B"10" is the operand of B-NOT and has the two positions of its literal (2023:8.3.3.6.4 GR3 c),
      *> so B-NOT gives 01, extended to 010000 beside B.
IDENTIFICATION DIVISION.
PROGRAM-ID. GR8829UL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 1(3) USAGE BIT VALUE B"101".
01 B PIC 1(6) USAGE NATIONAL VALUE B"110111".
01 G GROUP-USAGE BIT.
 02 G1 PIC 1(2) VALUE B"11".
 02 G2 PIC 1(2) VALUE B"01".
01 R PIC 1(8).
PROCEDURE DIVISION.
 COMPUTE R = A B-AND B DISPLAY "1 " R
 COMPUTE R = A B-OR B DISPLAY "2 " R
 COMPUTE R = A B-XOR B DISPLAY "3 " R
 COMPUTE R = B-NOT A B-OR B"0000000" DISPLAY "4 " R
 COMPUTE R = B-NOT (A B-OR B) DISPLAY "5 " R
 COMPUTE R = G B-XOR A DISPLAY "6 " R
 COMPUTE R = ALL B"10" B-AND B DISPLAY "7 " R
 COMPUTE R = B B-XOR ALL B"10" DISPLAY "8 " R
 COMPUTE R = B-NOT ALL B"10" B-AND B DISPLAY "9 " R
 IF (A B-OR B) = B"111111" DISPLAY "10 OK" ELSE DISPLAY "10 BAD".
 IF FUNCTION LENGTH (G) = 4 DISPLAY "11 OK" ELSE DISPLAY "11 BAD".
 STOP RUN.
