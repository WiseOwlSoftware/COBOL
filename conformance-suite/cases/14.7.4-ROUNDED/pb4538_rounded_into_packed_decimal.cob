*>--- conformance-case
*> id: pb4538_rounded_into_packed_decimal
*> rules: [GR-14.7.4.3-1, GR-11.9.6.3-2, GR-14.7.4.3-4, 2014-GR-11.9.5.2-2, 2014-GR-14.7.3.2-1, 2014-GR-14.7.3.2-4]
*> accept: {from: 2014}
*> requires: [A.3-23]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4538, PB4613. Fails on the fault that record is of: ADD ... ROUNDED into a PACKED-DECIMAL item truncates when
*> the addend has more decimal places.
*> §2023:14.7.4.3 1): "If the MODE phrase is not specified, the form of rounding is as described in 11.9.6, DEFAULT ROUNDED
*> clause." §2023:11.9.6.3 2): "If the DEFAULT ROUNDED clause is not specified, DEFAULT ROUNDED MODE IS
*> NEAREST-AWAY-FROM-ZERO is implied." §2023:14.7.4.3 4): with NEAREST-AWAY-FROM-ZERO "the arithmetic value is rounded to the
*> nearest value that can be represented in the resultant identifier". 0 + 77.105 is 77.105 (a tie, farther from zero is
*> 77.11), and -123.45 + 200.556 is 77.106 (nearest is 77.11).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4538FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P1 PIC S9(5)V99 PACKED-DECIMAL VALUE 0.
01 P2 PIC S9(5)V99 PACKED-DECIMAL VALUE -123.45.
01 P3 PIC S9(5)V99 PACKED-DECIMAL VALUE 0.
01 D1 PIC S9(5)V99 VALUE 0.
PROCEDURE DIVISION.
    ADD 77.105 TO P1 ROUNDED
    DISPLAY "P1 " P1
    ADD 200.556 TO P2 ROUNDED
    DISPLAY "P2 " P2
    COMPUTE P3 ROUNDED = 0 + 77.105
    DISPLAY "P3 " P3
    ADD 77.105 TO D1 ROUNDED
    DISPLAY "D1 " D1
    STOP RUN.
