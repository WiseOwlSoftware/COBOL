*>--- conformance-case
*> id: baseconvert-base-not-numeric
*> rules: [AR-15.12.3-1]
*> flag: {kind: syntax, at: {from: 2023}, why:
*>    "The argument rule states the number, class, category or type of
*>    an argument, and SR8 of the function-identifier sends to it"}
*> control: baseconvert_item_of_usage_display_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the number,
*> class, category, and type of argument-1 are given for intrinsic functions
*> in the definition of that intrinsic function". §2023:15.12.3 AR1 is such a
*> rule: "Argument-2 and argument-3 shall be positive nonzero
*> numeric integer literals or data items with unequal values in the range 2
*> to 16". A is an alphanumeric item, whatever its characters are.
*> Accepted by a compiler that takes the digits of A as the base 16.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BBCB.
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
    MOVE FUNCTION BASECONVERT(C A 10) TO R *> <<
    COMPUTE N = FUNCTION NUMVAL(R)
    DISPLAY N
    STOP RUN.
