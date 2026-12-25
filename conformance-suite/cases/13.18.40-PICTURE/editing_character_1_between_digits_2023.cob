*>--- conformance-case
*> id: editing_character_1_between_digits_2023
*> rules: [SR-13.18.40.3-12, GR-13.18.40.5-3, GR-13.18.40.5-7,
*>    GR-13.18.40.5-6]
*> accept: {from: 2023}
*> portable: unverified
*> source-format: free
*>---
*> NOT PORTABLE: the closing sentence of 13.18.40.6 gives 'es' the precedence of a non-floating 'cs',
*> which stands only as the first or second and as the last or penultimate symbol, so whether character-1
*> may stand between the digit positions of a numeric-edited item is doubtful.
*> WiseOwl accepts it (the conformance statement, D-EDITING-BETWEEN-DIGITS): the IS form is simple
*> insertion (13.18.40.5 rule 3) and constrains no neighbour.
*>   A  12 -> PIC 9L9: "1:2".
*>   B  5 -> PIC 9LL: the literal at each occurrence, "5::".
*>   C  5 -> PIC ZT9: T is immediately right of the 'Z' string, so it is part of it (rule 7) and is
*>      suppressed: "  5".
*>   D  55 -> PIC --9T9, T is "-" and a 9 stands between the floating string and T: "  5-5"; -55 -> the
*>      sign lands at the rightmost suppressed position (rule 6 a): " -5-5".
*>   E  0.5 -> PIC --.T9: the string ends at the decimal point, so T holds its literal: "  .-5";
*>      -0.5 -> " -.-5".
IDENTIFICATION DIVISION.
PROGRAM-ID. EDC1BETW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9L9 EDITING L IS ":".
01 B PIC 9LL EDITING L IS ":".
01 C PIC ZT9 EDITING T IS ":".
01 D PIC --9T9 EDITING T IS "-".
01 E PIC --.T9 EDITING T IS "-".
PROCEDURE DIVISION.
MAIN-P.
    MOVE 12 TO A
    MOVE 5 TO B C
    DISPLAY "A[" A "] B[" B "] C[" C "]"
    MOVE 55 TO D
    MOVE 0.5 TO E
    DISPLAY "D[" D "] E[" E "]"
    MOVE -55 TO D
    MOVE -0.5 TO E
    DISPLAY "D[" D "] E[" E "]"
    STOP RUN.
