*>--- conformance-case
*> id: rewrite_from_move_rules
*> rules: [GR-14.9.35.4-7, 2002-GR-14.8.33.3-6, 2014-GR-14.9.33.3-6]
*> accept: {from: 2002}
*> requires: [A.3-15, A.3-32, A.3-35]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.35.4 GR7: REWRITE record-name-1 FROM is "MOVE identifier-1 TO record-name-1 ... according to the rules specified
*> for the MOVE statement", then the REWRITE. The record is an elementary numeric item, so a copy of characters in place of
*> the MOVE shows: a numeric-edited sender is de-edited, a sender of another usage and scale is converted and aligned on the
*> decimal point, a longer one loses its high-order digit, and the subscript is evaluated once, before the MOVE changes
*> the item it comes from.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWMOVE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "RWMOVE.DAT" FILE STATUS IS S.
DATA DIVISION.
FILE SECTION.
FD F.
01 FR PIC S9(3)V9 SIGN IS TRAILING SEPARATE.
01 FX PIC X(5).
WORKING-STORAGE SECTION.
01 S PIC XX.
01 ED PIC ZZ9.9-.
01 BN PIC S9(4)V99 USAGE BINARY VALUE -1234.56.
01 TB.
   02 E PIC 9(2) OCCURS 4 TIMES.
PROCEDURE DIVISION.
M.
    MOVE "11223344" TO TB.
    OPEN OUTPUT F.
    PERFORM 4 TIMES MOVE 2 TO FR WRITE FR END-PERFORM.
    CLOSE F.
    OPEN I-O F.
    MOVE -12.5 TO ED.
    READ F. REWRITE FR FROM ED. DISPLAY S.
    READ F. REWRITE FR FROM BN. DISPLAY S.
    READ F. REWRITE FR FROM E(FR). DISPLAY S.
    READ F. REWRITE FR FROM 7. DISPLAY S.
    CLOSE F.
    OPEN INPUT F.
    PERFORM 4 TIMES READ F DISPLAY FX END-PERFORM.
    CLOSE F.
    STOP RUN.
