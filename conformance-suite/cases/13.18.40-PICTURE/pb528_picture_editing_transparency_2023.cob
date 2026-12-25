*>--- conformance-case
*> id: pb528_picture_editing_transparency_2023
*> rules: [SR-13.18.40.3-12, SR-13.18.40.3-14, SR-13.18.40.3-24,
*>    FMT-13.18.40.2]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> kb/Work PB528 / PB855 - the two forms of the EDITING phrase in a numeric-edited item, each symbol
      *> where 13.18.40.6 Table 10 allows the 'cs' of a non-floating insertion symbol, first or last.
      *>
      *> N01 99L EDITING L IS ":" with 12 - 13.18.40.5 rule 3 (simple insertion): character-1 inserts
      *>     literal-1 for either sign => "12:".
      *> N03 L99F EDITING L FOR NEGATIVE IS "-" EDITING F FOR POSITIVE IS "+" with -12 - SR24's "either
      *>     one or two extended editing sign control symbols may be used" and SR25's leftmost/rightmost
      *>     placement. Table 9: character-1 with the NEGATIVE phrase renders literal-2 over a negative
      *>     value, and the POSITIVE phrase renders spaces over one => "-12 ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB528EDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N01 PIC 99L EDITING L IS ":".
       01 N03 PIC L99F EDITING L FOR NEGATIVE IS "-"
                       EDITING F FOR POSITIVE IS "+".
       PROCEDURE DIVISION.
           MOVE 12 TO N01
           MOVE -12 TO N03
           DISPLAY "N01=[" N01 "]"
           DISPLAY "N03=[" N03 "]"
           STOP RUN.
