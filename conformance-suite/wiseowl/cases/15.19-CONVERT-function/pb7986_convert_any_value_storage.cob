*>--- conformance-case
*> id: pb7986_convert_any_value_storage
*> rules: [RV-15.19.4-2, AR-15.19.3-7]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> ANY reads the storage of argument-1 (§2023:15.19.3 AR7, §2023:15.19.4 RV2). Two determinations say what the storage of a value is that the
*> standard gives none: docs/CONFORMANCE.md D-B3 (a boolean literal and an expression of boolean operators are their characters, usage
*> DISPLAY) and D-B4 (a numeric literal, a numeric function and an arithmetic expression are the digits of their value, no sign).
*> ANUM reads characters, so there the sign is one of them. S is -41 and K is 7.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7986VS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B1 PIC 1(4) USAGE BIT VALUE B"0011".
01 B2 PIC 1(4) USAGE BIT VALUE B"0101".
01 S PIC S99 VALUE -41.
01 K PIC 99 VALUE 7.
PROCEDURE DIVISION.
    DISPLAY "BOOLEAN LITERAL " FUNCTION CONVERT(B"101" ANY ANUM HEX)
    DISPLAY "B-AND           " FUNCTION CONVERT(B1 B-AND B2 ANY ANUM HEX)
    DISPLAY "(BIT ITEM)      " FUNCTION CONVERT((B1) ANY ANUM HEX)
    DISPLAY "ABS             " FUNCTION CONVERT(FUNCTION ABS(K) ANY ANUM HEX)
    DISPLAY "MIN             " FUNCTION CONVERT(FUNCTION MIN(S 3) ANY ANUM HEX)
    DISPLAY "MIN, ANUM       " FUNCTION CONVERT(FUNCTION MIN(S 3) ANUM ANUM HEX)
    DISPLAY "EXPRESSION      " FUNCTION CONVERT(S + 0 ANY ANUM HEX)
    DISPLAY "LITERAL         " FUNCTION CONVERT(-41 ANY ANUM HEX)
    DISPLAY "LITERAL, ANUM   " FUNCTION CONVERT(-41 ANUM ANUM HEX)
    STOP RUN.
