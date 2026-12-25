*>--- conformance-case
*> id: substitute_scans_each_character_once
*> rules: [RV-15.87.4-3, RV-15.87.4-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> SUBSTITUTE goes on after a match at the character position behind it
*> (§2023:15.87.4 RV3): aaaa holds two occurrences of aa, not three. The
*> text put in place of an occurrence is not searched, neither for the
*> same argument-2 (a becomes aa once) nor for the next pair, which
*> starts after the previous substitution (§2023:15.87.4 RV4): AB becomes
*> BC. One replacement after the other over the whole string gives CC.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBSCAN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC X(8).
01 S4 PIC X(4) VALUE "aaaa".
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION SUBSTITUTE(S4 "aa" "x") TO R
    DISPLAY "[" R "]"
    MOVE FUNCTION SUBSTITUTE("aba" "a" "aa") TO R
    DISPLAY "[" R "]"
    MOVE FUNCTION SUBSTITUTE("AB" "A" "B" "B" "C") TO R
    DISPLAY "[" R "]"
    STOP RUN.
