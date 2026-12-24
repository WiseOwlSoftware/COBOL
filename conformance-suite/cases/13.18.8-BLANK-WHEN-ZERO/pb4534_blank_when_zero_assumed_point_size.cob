*>--- conformance-case
*> id: pb4534_blank_when_zero_assumed_point_size
*> rules: [GR-13.18.40.4-14, GR-13.18.8.4-2, 2014-GR-13.18.40.3-13, 2014-GR-13.18.8.3-2]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4534, PB4613. Fails on the fault that record is of: PIC 99V9 BLANK WHEN ZERO has length 4: the assumed decimal
*> point becomes a character position.
*> §2023:13.18.40.4 14): "The symbol 'V' indicates the position of the assumed decimal point for alignment purposes. The
*> symbol 'V' is not counted in the size of the item." §2023:13.18.8.4 2): for an item whose picture is category numeric,
*> "the BLANK WHEN ZERO clause defines the item as numeric-edited"; it does not add a character position. The item therefore
*> has 3 character positions: 12.3 is stored as the digits 123, and zero gives three spaces. Both rules are in the 2014
*> edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4534FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC 99V9 BLANK WHEN ZERO.
PROCEDURE DIVISION.
    MOVE 12.3 TO D
    DISPLAY "D [" D "] LENGTH " FUNCTION LENGTH (D)
    MOVE 0 TO D
    DISPLAY "Z [" D "]"
    STOP RUN.
