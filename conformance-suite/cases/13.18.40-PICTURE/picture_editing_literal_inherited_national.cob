*>--- conformance-case
*> id: picture_editing_literal_inherited_national
*> rules: [SR-13.18.40.3-9, GR-13.18.60.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> 13.18.40.3 SR9: "If USAGE IS NATIONAL is specified for the subject of the entry or if character-string-1 contains
*> the symbol 'N', literal-1, literal-2, and literal-3 shall be national literals." The USAGE clause written on the
*> group applies to G2 (13.18.60.4 GR1).
IDENTIFICATION DIVISION.
PROGRAM-ID. EDINHN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1 USAGE NATIONAL.
   02 G2 PIC 9T9 EDITING T IS N"::".
PROCEDURE DIVISION.
    MOVE 12 TO G2
    IF G2 = N"1::2" DISPLAY "NATIONAL LITERAL" ELSE DISPLAY "WRONG" END-IF
    STOP RUN.
