*>--- conformance-case
*> id: subtract_rounded_with_several_receivers_and_corr
*> rules: [FMT-14.9.44.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.44.2: format 1 writes ROUNDED for each receiver of its own;
*> format 3 writes it once, after the second group.
*> A and C are rounded: 5.0 - 1.24 = 3.76 is 3.8 and 10.0 - 1.24 = 8.76 is 8.8.
*> B is not: 3.76 is cut to 3.7. In format 3 both corresponding items are
*> rounded: 3.76 is 3.8 and 9.0 - 2.51 = 6.49 is 6.5; R has no corresponding
*> item. A compiler that takes one ROUNDED for the whole statement shows B 3.8
*> or C 8.7; one that drops it in format 3 shows P 3.7 and Q 6.4.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBRND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99V9 VALUE 5.0.
01 B PIC 99V9 VALUE 5.0.
01 C PIC 99V9 VALUE 10.0.
01 G1.
   05 P PIC 9V99 VALUE 1.24.
   05 Q PIC 9V99 VALUE 2.51.
01 G2.
   05 P PIC 99V9 VALUE 5.0.
   05 R PIC 99V9 VALUE 7.0.
   05 Q PIC 99V9 VALUE 9.0.
01 E PIC Z9.9.
PROCEDURE DIVISION.
M-1.
    SUBTRACT 1 0.24 FROM A ROUNDED B C ROUNDED
    MOVE A TO E DISPLAY "A" E
    MOVE B TO E DISPLAY "B" E
    MOVE C TO E DISPLAY "C" E
    SUBTRACT CORR G1 FROM G2 ROUNDED
    MOVE P OF G2 TO E DISPLAY "P" E
    MOVE Q OF G2 TO E DISPLAY "Q" E
    MOVE R OF G2 TO E DISPLAY "R" E
    STOP RUN.
