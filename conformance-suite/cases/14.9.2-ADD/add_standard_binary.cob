*>--- conformance-case
*> id: add_standard_binary
*> rules: [GR-14.9.2.4-1, GR-14.9.2.4-2, GR-14.9.2.4-3, 2014-GR-14.9.2.3-1, 2014-GR-14.9.2.3-2, 2014-GR-14.9.2.3-3]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> §2023:14.9.2.4 (§2014:14.9.2.3) GR1, GR2 and GR3: "When standard-decimal arithmetic or standard-binary arithmetic is
*> in effect", the result is that of an arithmetic expression with the operands in the order in which they are written:
*> (operand-11 + operand-12 + ...) and then (initial-evaluation + identifier-2) in format 1, (operand-11 + ... +
*> operand-2) in format 2, (operand-1 + operand-2) for each pair in format 3. The mode here is STANDARD-BINARY, a
*> processor-dependent element (§2023:A.3 item 2, §2014:A.3 item 2).
*> A standard-binary intermediate data item has "a maximum precision of 113 bits" (§2023:8.8.1.4.2, §2014:8.8.1.4.1).
*> 1.0E+30 needs 100 bits, so beside it the last bit is 2**-13. X, Y, S and L are exact in the form:
*> S is 2**-15, a quarter of that bit, and is lost when it is added to X; L is 2**-12 and is kept.
*>   TO-1   (X + S) + Y = X + Y = 0, and 0 + R1 = 0. Native arithmetic loses no digit and gives S.
*>   TO-2   (X + Y) + S = S, and S + R2 = 2 S. With the receiver first, R2 would be lost and the result S.
*>   TO-3   (X + L) + Y = L. In the 34 decimal digits of standard-decimal arithmetic L is lost: 0.
*>   GIV-1  (X + S) + Y = 0.   GIV-2  (X + Y) + S = S.   GIV-3  (X + L) + Y = L.
*>   CORR P 0.99999 + (1.0E+30 + 4) lies 0.00001 below 1.0E+30 + 5, less than half of the last bit, so it is that
*>          number; native arithmetic truncates the exact sum to ...0004.
*>   CORR Q 0.9996 + (1.0E+30 + 4) lies 0.0004, three times the last bit, below it, and is truncated to ...0004;
*>          standard-decimal arithmetic rounds the sum up to ...0005.
*> The limit of 31 digits on the composite of operands holds for native arithmetic only (§2023:14.7.7 SR2).
IDENTIFICATION DIVISION.
PROGRAM-ID. ADDSTBIN.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X  PIC S9(31) VALUE  1000000000000000000000000000000.
01 Y  PIC S9(31) VALUE -1000000000000000000000000000000.
01 S  PIC SV9(15) VALUE 0.000030517578125.
01 L  PIC SV9(15) VALUE 0.000244140625.
01 R  PIC 9V9(15) VALUE 0.
01 E  PIC 9.9(15).
01 SRC.
   05 P PIC V9(5) VALUE 0.99999.
   05 Q PIC V9(5) VALUE 0.9996.
01 DST.
   05 P PIC 9(31) VALUE 1000000000000000000000000000004.
   05 Q PIC 9(31) VALUE 1000000000000000000000000000004.
01 W  PIC Z(30)9.
PROCEDURE DIVISION.
MAIN-P.
    ADD X S Y TO R
    MOVE R TO E
    DISPLAY "TO-1   " E
    MOVE S TO R
    ADD X Y S TO R
    MOVE R TO E
    DISPLAY "TO-2   " E
    MOVE 0 TO R
    ADD X L Y TO R
    MOVE R TO E
    DISPLAY "TO-3   " E
    MOVE 9 TO R
    ADD X S Y GIVING R
    MOVE R TO E
    DISPLAY "GIV-1  " E
    ADD X Y S GIVING R
    MOVE R TO E
    DISPLAY "GIV-2  " E
    ADD X L TO Y GIVING R
    MOVE R TO E
    DISPLAY "GIV-3  " E
    ADD CORRESPONDING SRC TO DST
    MOVE P OF DST TO W
    DISPLAY "CORR P " W
    MOVE Q OF DST TO W
    DISPLAY "CORR Q " W
    STOP RUN.
END PROGRAM ADDSTBIN.
