*>--- conformance-case
*> id: subtract_standard_binary
*> rules: [GR-14.9.44.4-1, GR-14.9.44.4-2, GR-14.9.44.4-3, 2014-GR-14.9.40.3-1, 2014-GR-14.9.40.3-2, 2014-GR-14.9.40.3-3,
*>    SR-14.9.44.3-1]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> §2023:14.9.44.4 (§2014:14.9.40.3) GR1, GR2 and GR3: when standard-binary arithmetic is in effect, the result is that
*> of an arithmetic expression with the operands in the order in which they are written: in format 1 the initial
*> evaluation (operand-11 + operand-12 + ...) and then (identifier-2 - initial-evaluation), in format 2 (operand-2 -
*> (operand-11 + operand-12 + ...)), in format 3 the difference of each pair. The mode here is STANDARD-BINARY, a
*> processor-dependent element (§2023:A.3 item 2, §2014:A.3 item 2).
*> A standard-binary intermediate data item has "a maximum precision of 113 bits" (§2023:8.8.1.4.2, §2014:8.8.1.4.1).
*> 1.0E+30 needs 100 bits, so beside it the last bit is 2**-13. X, Y, S and L are exact in the form:
*> S is 2**-15, a quarter of that bit, and is lost when it is added to X; L is 2**-12 and is kept.
*>   FROM-1  1 - ((X + S) + Y) = 1 - 0 = 1. Native arithmetic loses no digit and gives 1 - S.
*>   FROM-2  S - (X + Y) = S. With one operand after the other taken from the receiver, S - X loses S: 0.
*>   FROM-3  1 - ((X + L) + Y) = 1 - L. In the 34 decimal digits of standard-decimal arithmetic L is lost: 1.
*>   GIV-1, GIV-2, GIV-3  the same three, from operand-2 into another item.
*>   CORR    1.0E+30 - 0.000055 lies less than half of the last bit (0.000061) below 1.0E+30, so it is that number.
*>           Native arithmetic is exact and standard-decimal arithmetic gives 9...9.9999: both truncate to thirty nines.
*> The limit of 31 digits on the composite of operands holds for native arithmetic only (§2023:14.7.7 SR2).
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBSTBIN.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X  PIC S9(31) VALUE  1000000000000000000000000000000.
01 Y  PIC S9(31) VALUE -1000000000000000000000000000000.
01 S  PIC SV9(15) VALUE 0.000030517578125.
01 L  PIC SV9(15) VALUE 0.000244140625.
01 R  PIC 9V9(15) VALUE 1.
01 E  PIC 9.9(15).
01 SRC.
   05 P PIC V9(6) VALUE 0.000055.
01 DST.
   05 P PIC 9(31) VALUE 1000000000000000000000000000000.
01 W  PIC Z(30)9.
PROCEDURE DIVISION.
MAIN-P.
    SUBTRACT X S Y FROM R
    MOVE R TO E
    DISPLAY "FROM-1 " E
    MOVE S TO R
    SUBTRACT X Y FROM R
    MOVE R TO E
    DISPLAY "FROM-2 " E
    MOVE 1 TO R
    SUBTRACT X L Y FROM R
    MOVE R TO E
    DISPLAY "FROM-3 " E
    MOVE 9 TO R
    SUBTRACT X S Y FROM 1 GIVING R
    MOVE R TO E
    DISPLAY "GIV-1  " E
    SUBTRACT X Y FROM S GIVING R
    MOVE R TO E
    DISPLAY "GIV-2  " E
    SUBTRACT X L Y FROM 1 GIVING R
    MOVE R TO E
    DISPLAY "GIV-3  " E
    SUBTRACT CORRESPONDING SRC FROM DST
    MOVE P OF DST TO W
    DISPLAY "CORR   " W
    STOP RUN.
END PROGRAM SUBSTBIN.
