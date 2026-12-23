*>--- conformance-case
*> id: picture-editing-currency-after-floating-extended
*> rules: [SR-13.18.40.3-26]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.40.3 SR26: "the currency symbol when used shall be either the leftmost symbol in character-string-1,
*> optionally preceded by character-1, or the rightmost symbol". The second T is a digit position, so $ is neither.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURMID.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC TT$99 EDITING T FOR NEGATIVE IS "-".
PROCEDURE DIVISION.
    MOVE 123 TO A
    STOP RUN.
