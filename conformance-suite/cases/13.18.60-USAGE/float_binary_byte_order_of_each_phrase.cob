*>--- conformance-case
*> id: float_binary_byte_order_of_each_phrase
*> rules: [2014-GR-13.18.60.3-18, GR-13.18.60.4-19, 2014-FMT-13.18.60.1,
*>    FMT-13.18.60.2, 2014-SR-11.9.7.2-2, SR-11.9.8.3-2, 2014-SR-11.9.7.2-3,
*>    SR-11.9.8.3-3]
*> accept: {from: 2014}
*> requires: [A.3-12, A.3-17, A.3-18]
*> source-format: free
*>---
*> §2023:13.18.60.4 GR19: "The HIGH-ORDER-LEFT phrase specifies that the
*> endianness of the data item is big-endian. The HIGH-ORDER-RIGHT phrase
*> specifies that the endianness of the data item is little-endian." With
*> neither phrase, the FLOAT-BINARY clause "specifies which of these
*> phrases is implied" (§2023:11.9.8). The rule is §2014:13.18.60.3 GR18.
*> 1.5 is 3FC00000 in the format binary32 of ISO/IEC 60559 (GR14). L has
*> the byte 3F first, R has it last, and D, with neither phrase, has the
*> order that the FLOAT-BINARY clause of its own program implies: that of
*> R in FLTORDER, that of L in FLTORDEL. A compiler that ignores a phrase
*> or the clause has one order for two of the three items in one of the
*> programs.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLTORDER.
OPTIONS.
    FLOAT-BINARY DEFAULT IS HIGH-ORDER-RIGHT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  L USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
01  LX REDEFINES L PIC X(4).
01  R USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
01  RX REDEFINES R PIC X(4).
01  D USAGE FLOAT-BINARY-32.
01  DX REDEFINES D PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1.5 TO L R D
    IF LX = X"3FC00000" DISPLAY "L BIG-ENDIAN" ELSE DISPLAY "L OTHER" END-IF
    IF RX = X"0000C03F" DISPLAY "R LITTLE-ENDIAN" ELSE DISPLAY "R OTHER" END-IF
    IF DX = X"0000C03F" DISPLAY "D LITTLE-ENDIAN" ELSE DISPLAY "D OTHER" END-IF
    CALL "FLTORDEL"
    STOP RUN.
END PROGRAM FLTORDER.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLTORDEL.
OPTIONS.
    FLOAT-BINARY DEFAULT IS HIGH-ORDER-LEFT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  L USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
01  LX REDEFINES L PIC X(4).
01  R USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
01  RX REDEFINES R PIC X(4).
01  D USAGE FLOAT-BINARY-32.
01  DX REDEFINES D PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1.5 TO L R D
    IF LX = X"3FC00000" DISPLAY "L BIG-ENDIAN" ELSE DISPLAY "L OTHER" END-IF
    IF RX = X"0000C03F" DISPLAY "R LITTLE-ENDIAN" ELSE DISPLAY "R OTHER" END-IF
    IF DX = X"3FC00000" DISPLAY "D BIG-ENDIAN" ELSE DISPLAY "D OTHER" END-IF
    GOBACK.
END PROGRAM FLTORDEL.
