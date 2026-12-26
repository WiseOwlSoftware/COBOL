*>--- conformance-case
*> id: baseconvert_item_of_usage_display_control
*> rules: [AR-15.12.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of baseconvert-argument-1-of-usage-binary and
*> baseconvert-base-not-numeric: argument-1 is an item of usage display and
*> the base is a numeric integer item. The digits 0255 in base 16 are
*> 2 * 256 + 5 * 16 + 5 = 597.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BBCD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC 9(4) VALUE 255.
01 NI PIC 9(3) VALUE 101.
01 S PIC S9(3) VALUE 101.
01 V PIC 9(3)V9 VALUE 101.
01 B PIC 99 VALUE 16.
01 A PIC X(2) VALUE "16".
01 R PIC X(4).
01 N PIC ZZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION BASECONVERT(C B 10) TO R
    COMPUTE N = FUNCTION NUMVAL(R)
    DISPLAY N
    STOP RUN.
