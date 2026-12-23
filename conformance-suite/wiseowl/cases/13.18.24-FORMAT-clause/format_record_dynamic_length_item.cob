*>--- conformance-case
*> id: format_record_dynamic_length_item
*> rules: [GR-13.18.24.4-2, GR-13.18.24.4-4, GR-13.18.24.4-10, GR-13.18.24.4-11,
*>    2014-GR-13.18.24.3-11]
*> accept: {from: 2014}
*> constructs: [format-clause-2002, dynamic-length-item-2014]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.24.4 GR2 a) selects the one record description entry of the file, here an elementary dynamic-length item (13.18.19), alphanumeric for F and
*> national for G. FORMAT CHARACTER selects it for formatting (GR4) and this implementation's representation of such an item is the item itself (GR10,
*> Annex A.1 item 84), so each record on the medium is the item's characters at the length it has when written, and a READ restores the item at that
*> length (GR11; 15.50.4 rule 6: LENGTH of a dynamic-length item is its current length in bytes, two to a national character). No SELECT WHEN clause can
*> stand beside it: 13.16.3 SR18 permits none with DYNAMIC LENGTH. Why it can fail: the record written at the LIMIT's length or at none, or read back
*> at the length of another record.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTDYNR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTDYNR.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT G ASSIGN TO "FMTDYNRN.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F FORMAT CHARACTER DATA.
01 R PIC X DYNAMIC LENGTH LIMIT 40.
FD G FORMAT CHARACTER DATA.
01 RN PIC N DYNAMIC LENGTH LIMIT 20.
WORKING-STORAGE SECTION.
01 WS-IN PIC X(10) VALUE ALL ".".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "ABC" TO R.
    WRITE R.
    MOVE "DEFGHIJ" TO R.
    WRITE R.
    MOVE "K" TO R.
    WRITE R.
    CLOSE F.
    OPEN INPUT F.
    READ F.
    DISPLAY "[" R "] " FUNCTION LENGTH(R).
    READ F.
    DISPLAY "[" R "] " FUNCTION LENGTH(R).
    READ F INTO WS-IN.
    DISPLAY "[" R "] " FUNCTION LENGTH(R) " [" WS-IN "]".
    CLOSE F.
    OPEN OUTPUT G.
    MOVE N"WXY" TO RN.
    WRITE RN.
    CLOSE G.
    OPEN INPUT G.
    READ G.
    DISPLAY "[" RN "] " FUNCTION LENGTH(RN).
    CLOSE G.
    STOP RUN.
