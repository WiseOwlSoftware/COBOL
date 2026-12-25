*>--- conformance-case
*> id: divide_standard_binary
*> rules: [GR-14.9.12.4-1, GR-14.9.12.4-7, 2014-GR-14.9.11.3-1, 2014-GR-14.9.11.3-7,
*>    GR-14.7.7-3]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> §2023:14.9.12.4 (§2014:14.9.11.3) GR1 and GR7: "standard-binary arithmetic is in effect", so the quotient is the
*> result of the arithmetic expression (dividend / divisor) and the remainder that of (dividend -
*> (subsidiary-quotient * divisor)). STANDARD-BINARY is a processor-dependent element (§2023:A.3 item 2, §2014:A.3
*> item 2). Each operation rounds its result to "a maximum precision of 113 bits" (§2023:8.8.1.4.2, §2014:8.8.1.4.1).
*> Every operand below is exact in that form.
*>   Q1, Q2  1.0E+15 / (1.0E+15 + 1) is 1 - 1.0E-15 + 1.0E-30 - 1.0E-45 + ..., 1.0E-45 below a number of 30 decimal
*>           places. The 113-bit number nearest to it lies 4.5E-35 above it, so 30 places of it end in 1. Of the exact
*>           quotient, as in native arithmetic, they end in 0. Q1 is of format 2 and Q2 of format 3.
*>   T, R    The divisor is 3 + 2**-30. The integer part of the quotient, T, is
*>           411522629913398824602955450359, and the exact product of T and the divisor lies
*>           1.006071099080145359039306640625 below V. V needs 100 bits before the binary point, so the 113-bit
*>           product is a multiple of 2**-13; the nearest is V - 4121 / 4096, and R is 4121 / 4096 = 1.006103515625. Native
*>           arithmetic gives the exact 1.00607...; standard-decimal arithmetic, with 34 decimal digits, 1.006.
IDENTIFICATION DIVISION.
PROGRAM-ID. DIVSTBIN.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(16) VALUE 1000000000000000.
01 B PIC 9(16) VALUE 1000000000000001.
01 Q PIC 9.9(30).
01 V PIC 9(31) VALUE 1234567890123456789012345678901.
01 D PIC 9V9(30) VALUE 3.000000000931322574615478515625.
01 T PIC 9(31).
01 R PIC 9V9(30).
01 TE PIC Z(30)9.
01 RE PIC 9.9(30).
PROCEDURE DIVISION.
MAIN-P.
    DIVIDE B INTO A GIVING Q
    DISPLAY "Q1 " Q
    MOVE 0 TO Q
    DIVIDE A BY B GIVING Q
    DISPLAY "Q2 " Q
    DIVIDE D INTO V GIVING T REMAINDER R
    MOVE T TO TE
    MOVE R TO RE
    DISPLAY "T  " TE
    DISPLAY "R  " RE
    STOP RUN.
END PROGRAM DIVSTBIN.
