*>--- conformance-case
*> id: usage_float_decimal_byte_order
*> rules: [GR-13.18.60.4-19, 2014-GR-13.18.60.3-18, SR-11.9.9.3-5,
*>    2014-SR-11.9.8.2-5]
*> accept: {from: 2014}
*> requires: [A.3-13, A.3-19, A.3-20, A.3-21]
*> source-format: free
*>---
*> §2023:13.18.60.4 GR19 (§2014:13.18.60.3 GR18): HIGH-ORDER-LEFT is
*> big-endian, HIGH-ORDER-RIGHT little-endian, and "if neither the
*> HIGH-ORDER-LEFT phrase nor the HIGH-ORDER-RIGHT phrase is specified,
*> 11.9.9, FLOAT-DECIMAL clause, specifies which of these phrases is
*> implied". The clause says HIGH-ORDER-RIGHT in FLTDORD and
*> HIGH-ORDER-LEFT in FLTDORDL, so an order that a compiler gives such an
*> item without reading the clause is wrong in one of the two.
*> 1.5 as 15 times 10 to the power -1 in the decimal encoding of
*> decimal64: sign 0, exponent 397 (398 - 1), and the digits 015 in the
*> last ten bits: 2234000000000015. The program writes these bytes from
*> left to right into L (and into D of FLTDORDL) and from right to left
*> into R and D, and each item
*> is 1.5 when its bytes are read in the order that its phrase, or for D
*> the clause, states. In the other order the exponent and the digits are
*> others, so a compiler that ignores a phrase or the clause does not find
*> 1.5 in one of the three items.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLTDORD.
OPTIONS.
    FLOAT-DECIMAL DEFAULT IS DECIMAL-ENCODING HIGH-ORDER-RIGHT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  L USAGE FLOAT-DECIMAL-16 DECIMAL-ENCODING HIGH-ORDER-LEFT.
01  LX REDEFINES L PIC X(8).
01  R USAGE FLOAT-DECIMAL-16 DECIMAL-ENCODING HIGH-ORDER-RIGHT.
01  RX REDEFINES R PIC X(8).
01  D USAGE FLOAT-DECIMAL-16.
01  DX REDEFINES D PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE X"2234000000000015" TO LX
    MOVE X"1500000000003422" TO RX DX
    IF L = 1.5 DISPLAY "L BIG-ENDIAN" ELSE DISPLAY "L OTHER" END-IF
    IF R = 1.5 DISPLAY "R LITTLE-ENDIAN" ELSE DISPLAY "R OTHER" END-IF
    IF D = 1.5 DISPLAY "D LITTLE-ENDIAN" ELSE DISPLAY "D OTHER" END-IF
    CALL "FLTDORDL"
    STOP RUN.
END PROGRAM FLTDORD.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLTDORDL.
OPTIONS.
    FLOAT-DECIMAL DEFAULT IS DECIMAL-ENCODING HIGH-ORDER-LEFT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  D USAGE FLOAT-DECIMAL-16.
01  DX REDEFINES D PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE X"2234000000000015" TO DX
    IF D = 1.5 DISPLAY "D BIG-ENDIAN" ELSE DISPLAY "D OTHER" END-IF
    GOBACK.
END PROGRAM FLTDORDL.
