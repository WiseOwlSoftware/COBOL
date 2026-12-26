*>--- conformance-case
*> id: baseconvert_unsigned_integer_item_control
*> rules: [AR-15.12.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of baseconvert-signed-item-below-base-11 and
*> baseconvert-item-with-a-decimal-place-below-base-11: argument-1 is an
*> unsigned integer item. The digits 101 in base 2 are 5.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BBCN.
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
    MOVE FUNCTION BASECONVERT(NI 2 16) TO R
    COMPUTE N = FUNCTION NUMVAL(R)
    DISPLAY N
    STOP RUN.
