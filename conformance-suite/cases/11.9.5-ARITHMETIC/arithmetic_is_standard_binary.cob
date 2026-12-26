*>--- conformance-case
*> id: arithmetic_is_standard_binary
*> rules: [FMT-11.9.5.1, 2014-FMT-11.9.4.1, GR-14.7.7-3,
*>    2014-GR-14.7.6-3]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> §2023:11.9.5.1 (§2014:11.9.4.1), the general format of the ARITHMETIC clause: the STANDARD-BINARY phrase. The
*> phrase is processor-dependent (§2023:A.3 item 2, §2014:A.3 item 2). 7 / 2 is exact in a standard-binary
*> intermediate data item (§2023:8.8.1.4), so the results are 3.5 and 7.0.
*> §2023:14.7.7 GR3: "each arithmetic statement is defined in terms of one or more arithmetic expressions", so the ADD
*> is the sum X + Z + Y in the same arithmetic. X is 10 ** 30, Y its
*> negative and Z 0.00001. A standard-binary intermediate data item has a significand of 113 bits, so two neighbours
*> of 10 ** 30 lie 2 ** -13 = 0.0001220703125 apart, X + Z is rounded to X, and X + Z + Y is zero. A compiler that adds in
*> decimal has the sum 0.00001.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARSTBIN.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9V9 VALUE 0.
01 E PIC 9.9.
01 X PIC S9(31) VALUE 1000000000000000000000000000000.
01 Y PIC S9(31) VALUE -1000000000000000000000000000000.
01 Z PIC 9V9(5) VALUE 0.00001.
01 G PIC 9V9(5) VALUE 5.
01 GE PIC 9.9(5).
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R = 7 / 2
    MOVE R TO E
    DISPLAY E
    ADD R TO R
    MOVE R TO E
    DISPLAY E
    ADD X Z Y GIVING G
    MOVE G TO GE
    DISPLAY GE
    STOP RUN.
END PROGRAM ARSTBIN.
