*>--- conformance-case
*> id: usage_float_binary_128_with_and_without_endianness
*> rules: [FMT-13.18.60.2, 2014-FMT-13.18.60.1, GR-13.18.60.4-16, 2014-GR-13.18.60.3-15, GR-13.18.60.4-19,
*>    2014-GR-13.18.60.3-18, DOC-A.3-17]
*> accept: {from: 2014}
*> requires: [A.3-17-quad, A.3-18]
*> source-format: free
*>---
*> §2023:13.18.60.2 (§2014:13.18.60.1) prints "FLOAT-BINARY-128
*> [ endianness-phrase ]". N has no phrase, L and R have one each; each
*> holds 1.5, which every binary format holds exactly.
*> GR16 (§2014: GR15): the format is the 128-bit basic binary interchange
*> format: sign 0, 15 bits of exponent 16383 (3FFF), fraction 1000...;
*> GR19 (§2014: GR18) gives the order of the bytes, and the bytes of R are
*> those of L from the last to the first.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLT128EN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  N USAGE FLOAT-BINARY-128.
01  L USAGE FLOAT-BINARY-128 HIGH-ORDER-LEFT.
01  LX REDEFINES L PIC X(16).
01  R USAGE FLOAT-BINARY-128 HIGH-ORDER-RIGHT.
01  RX REDEFINES R PIC X(16).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1.5 TO N L R
    IF N = 1.5 DISPLAY "N 1.5" ELSE DISPLAY "N OTHER" END-IF
    IF L = 1.5 DISPLAY "L 1.5" ELSE DISPLAY "L OTHER" END-IF
    IF R = 1.5 DISPLAY "R 1.5" ELSE DISPLAY "R OTHER" END-IF
    IF LX = X"3FFF8000000000000000000000000000"
        DISPLAY "L BIG-ENDIAN" ELSE DISPLAY "L OTHER BYTES" END-IF
    IF RX = X"0000000000000000000000000080FF3F"
        DISPLAY "R LITTLE-ENDIAN" ELSE DISPLAY "R OTHER BYTES" END-IF
    STOP RUN.
