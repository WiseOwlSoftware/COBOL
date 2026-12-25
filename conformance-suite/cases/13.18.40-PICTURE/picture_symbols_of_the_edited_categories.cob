*>--- conformance-case
*> id: picture_symbols_of_the_edited_categories
*> rules: [GR-13.18.40.4-7, GR-13.18.40.4-10]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:13.18.40.4 GR7: "at least one symbol 'A' or one symbol 'X', and"
*> "at least one instance of character-1 or one of the symbols from the set
*> 'B', '0', '/'" §2023:13.18.40.4 GR10: "at least one symbol 'N', and" "at
*> least one instance of character-1 or one of the symbols from the set
*> 'B', '0', '/'"
*> Each item takes the insertion character of its picture, as an item of an
*> edited category does and one of the category alphabetic, alphanumeric or
*> national does not. The first two have the symbol A alone with an
*> insertion symbol; E3 and N1 have character-1 as their only one.
*> INITIALIZE by category then reaches the same items and neither P1 nor
*> P2.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICEDCAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  G.
    05  E1 PIC AA/A0A.
    05  E2 PIC ABA.
    05  E3 PIC XTX EDITING T IS "::".
    05  P1 PIC AA.
01  H.
    05  N1 PIC NNTNN EDITING T IS N"::".
    05  P2 PIC NN.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "PQRS" TO E1 E2 E3 P1
    DISPLAY "[" E1 "][" E2 "][" E3 "][" P1 "]"
    MOVE N"WXYZ" TO N1 P2
    IF N1 = N"WX::YZ" DISPLAY "WX::YZ" ELSE DISPLAY "NOT EDITED" END-IF
    INITIALIZE G REPLACING ALPHANUMERIC-EDITED DATA BY "KLMN"
    DISPLAY "[" E1 "][" E2 "][" E3 "][" P1 "]"
    INITIALIZE H REPLACING NATIONAL-EDITED DATA BY N"FGHI"
    IF N1 = N"FG::HI" AND P2 = N"WX" DISPLAY "FG::HI AND WX" ELSE DISPLAY "OTHER ITEMS" END-IF
    STOP RUN.
