*>--- conformance-case
*> id: float_binary_default_high_order_right
*> rules: [FMT-11.9.8.2, SR-11.9.8.3-3, 2014-FMT-11.9.7.1, 2014-SR-11.9.7.2-3,
*>    DOC-A.3-12, DOC-A.3-18, FMT-13.18.60.2]
*> accept: {from: 2014}
*> requires: [A.3-12, A.3-17, A.3-18]
*> source-format: free
*>---
*> §2014:11.9.7.2 SR3: "When the HIGH-ORDER-RIGHT phrase is specified, the HIGH-ORDER-RIGHT phrase is implied for the USAGE
*> clause in the data description entry of any data item described with a standard binary floating-point usage in which an
*> endianness-phrase is not specified."
*> The usages fix the bytes: FLOAT-BINARY-32 and -64 are the binary32 and binary64 formats of ISO/IEC/IEEE 60559
*> (§2014:13.18.60.3 GR13, GR14) and the phrase their order. A group MOVE copies bytes with no conversion, so the items
*> of G2, described with HIGH-ORDER-RIGHT, have the values of the items of G1 only when the phrase is implied for G1. An
*> implementation that leaves G1 in another order (its own default, or HIGH-ORDER-LEFT) shows other values.
*> float_binary_default_high_order_left is the same program for the other phrase: a compiler that ignores the clause
*> fails one of the two. DEFAULT is the one required word between the keywords: IS is omitted here.
IDENTIFICATION DIVISION.
PROGRAM-ID. FBRIGHT.
OPTIONS.
    FLOAT-BINARY DEFAULT HIGH-ORDER-RIGHT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 A1 USAGE FLOAT-BINARY-64.
   05 B1 USAGE FLOAT-BINARY-32.
01 G2.
   05 A2 USAGE FLOAT-BINARY-64 HIGH-ORDER-RIGHT.
   05 B2 USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
01 E PIC -9.99.
PROCEDURE DIVISION.
M1.
    MOVE 1.5 TO A1
    MOVE -2.25 TO B1
    MOVE 0 TO A2 B2
    MOVE G1 TO G2
    IF A2 = 1.5
        DISPLAY "FLOAT-BINARY-64 SAME ORDER"
        MOVE A2 TO E
        DISPLAY E
    ELSE
        DISPLAY "FLOAT-BINARY-64 OTHER ORDER"
    END-IF
    IF B2 = -2.25
        DISPLAY "FLOAT-BINARY-32 SAME ORDER"
        MOVE B2 TO E
        DISPLAY E
    ELSE
        DISPLAY "FLOAT-BINARY-32 OTHER ORDER"
    END-IF
    STOP RUN.
