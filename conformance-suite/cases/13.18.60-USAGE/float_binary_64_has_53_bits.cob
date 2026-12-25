*>--- conformance-case
*> id: float_binary_64_has_53_bits
*> rules: [2014-GR-13.18.60.3-14, GR-13.18.60.4-15]
*> accept: {from: 2014}
*> requires: [A.3-17, A.3-18]
*> source-format: free
*>---
*> §2023:13.18.60.4 GR15: "The FLOAT-BINARY-64 phrase specifies that the
*> data item is a floating-point data item in 64-bit basic binary
*> interchange format". The rule is §2014:13.18.60.3 GR14.
*> The format has 53 bits, so an integer up to 2**53 = 9007199254740992 is
*> exact and 9007199254740993 is not in the format. A compiler with a
*> longer format keeps the second number, and one with a shorter format
*> does not keep the first.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLT64BIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  F USAGE FLOAT-BINARY-64.
01  N PIC 9(16).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 9007199254740991 TO N
    MOVE N TO F
    MOVE 0 TO N
    MOVE F TO N
    IF N = 9007199254740991 DISPLAY "2**53 - 1 KEPT" ELSE DISPLAY "2**53 - 1 LOST" END-IF
    MOVE 9007199254740993 TO N
    MOVE N TO F
    MOVE F TO N
    IF N = 9007199254740993 DISPLAY "2**53 + 1 KEPT" ELSE DISPLAY "2**53 + 1 NOT IN THE FORMAT" END-IF
    STOP RUN.
