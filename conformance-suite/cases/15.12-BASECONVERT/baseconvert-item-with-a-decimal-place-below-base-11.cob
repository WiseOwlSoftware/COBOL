*>--- conformance-case
*> id: baseconvert-item-with-a-decimal-place-below-base-11
*> rules: [AR-15.12.3-1]
*> flag: {kind: syntax, at: {from: 2023}, why:
*>    "The argument rule states the number, class, category or type of
*>    an argument, and SR8 of the function-identifier sends to it"}
*> control: baseconvert_unsigned_integer_item_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the number,
*> class, category, and type of argument-1 are given for intrinsic functions
*> in the definition of that intrinsic function". §2023:15.12.3 AR1 is such a
*> rule: argument-1, "if the base specified in argument-2 is less
*> than 11, shall also be an unsigned integer data item or literal". The base
*> is 2 and V is an unsigned numeric item with a decimal place. Its value is
*> 101, so only its description is at fault.
*> Accepted by a compiler that asks for a numeric item and not for an
*> integer.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BBCF.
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
    MOVE FUNCTION BASECONVERT(V 2 16) TO R *> <<
    COMPUTE N = FUNCTION NUMVAL(R)
    DISPLAY N
    STOP RUN.
