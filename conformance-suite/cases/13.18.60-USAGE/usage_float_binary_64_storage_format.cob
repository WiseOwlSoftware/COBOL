*>--- conformance-case
*> id: usage_float_binary_64_storage_format
*> rules: [GR-13.18.60.4-15, 2014-GR-13.18.60.3-14, GR-13.18.60.4-19,
*>    2014-GR-13.18.60.3-18, 2014-FMT-13.18.60.1]
*> accept: {from: 2014}
*> requires: [A.3-12, A.3-17, A.3-18]
*> source-format: free
*>---
*> §2023:13.18.60.4 GR15: "The FLOAT-BINARY-64 phrase specifies that the
*> data item is a floating-point data item in 64-bit basic binary
*> interchange format". GR19 gives the order of its bytes: big-endian for
*> HIGH-ORDER-LEFT, little-endian for HIGH-ORDER-RIGHT, and with neither
*> phrase what the FLOAT-BINARY clause implies. The rules are GR14 and
*> GR18 of §2014:13.18.60.3.
*> 1.5 in binary64: sign 0, exponent 1023 (3FF), fraction 1000...:
*> 3FF8000000000000. -2.25: sign 1, exponent 1024, fraction 0010...:
*> C002000000000000. A compiler with 53 bits in another layout, or one
*> that obeys the phrases for FLOAT-BINARY-32 alone, shows other bytes.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLT64FMT.
OPTIONS.
    FLOAT-BINARY DEFAULT IS HIGH-ORDER-RIGHT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  L USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
01  LX REDEFINES L PIC X(8).
01  R USAGE FLOAT-BINARY-64 HIGH-ORDER-RIGHT.
01  RX REDEFINES R PIC X(8).
01  D USAGE FLOAT-BINARY-64.
01  DX REDEFINES D PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1.5 TO L R D
    IF LX = X"3FF8000000000000" DISPLAY "L BIG-ENDIAN" ELSE DISPLAY "L OTHER" END-IF
    IF RX = X"000000000000F83F" DISPLAY "R LITTLE-ENDIAN" ELSE DISPLAY "R OTHER" END-IF
    IF DX = X"000000000000F83F" DISPLAY "D LITTLE-ENDIAN" ELSE DISPLAY "D OTHER" END-IF
    MOVE -2.25 TO L R
    IF LX = X"C002000000000000" DISPLAY "L BINARY64" ELSE DISPLAY "L OTHER" END-IF
    IF RX = X"00000000000002C0" DISPLAY "R BINARY64" ELSE DISPLAY "R OTHER" END-IF
    STOP RUN.
