*>--- conformance-case
*> id: picture-second-extended-sign-before-currency
*> rules: [SR-13.18.40.3-25]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: picture-second-extended-sign-before-currency-control
*> source-format: free
*>---
*> §2023:13.18.40.3 SR25: "When extended editing sign control symbols are used and two are specified, the first occurrence
*> of the EDITING phrase shall be for the leftmost symbol in character-string-1 and the second occurrence shall be for the
*> rightmost symbol in character-string-1."
*> The phrases stand in the order of the symbols, L is the leftmost one, but F is followed by the currency symbol, which
*> SR26 allows as "the rightmost symbol in character-string-1".
*> Fails if only the order of the two EDITING phrases is checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. PESCUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC L99F$ EDITING L FOR NEGATIVE IS "(" EDITING F FOR NEGATIVE IS ")". *> <<
PROCEDURE DIVISION.
MAIN-P.
    MOVE -12 TO A
    DISPLAY A
    STOP RUN.
