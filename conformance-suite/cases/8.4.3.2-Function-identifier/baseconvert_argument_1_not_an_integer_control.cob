*>--- conformance-case
*> id: baseconvert_argument_1_not_an_integer_control
*> rules: [SR-8.4.3.2.3-8, AR-15.12.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of baseconvert-argument-1-not-an-integer: the marked line
*> holds the nearest legal text. §2023:15.12.3 AR1 is such a rule:
*> argument-1, "if the base specified in argument-2 is less than 11, shall
*> also be an unsigned integer data item or literal". The base is the
*> literal 2. AN is an alphanumeric item, whatever its characters are; NI
*> is an unsigned integer item.
IDENTIFICATION DIVISION.
PROGRAM-ID. BASARGAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(4) VALUE "1010".
01 NI PIC 9(4) VALUE 1010.
01 B2 PIC 99 VALUE 2.
01 B16 PIC 99 VALUE 16.
01 BV PIC 99V9 VALUE 2.
01 BW PIC 99V9 VALUE 16.
01 R PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION BASECONVERT(NI 2 16) TO R *> <<
    DISPLAY "[" R "]"
    STOP RUN.
