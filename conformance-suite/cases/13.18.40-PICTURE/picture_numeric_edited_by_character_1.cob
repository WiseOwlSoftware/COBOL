      *>--- conformance-case
      *> id: picture_numeric_edited_by_character_1
      *> rules: [GR-13.18.40.4-13, GR-13.18.40.5-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR13 a): "at least one symbol '9' and at
      *> least one instance of character-1" define a fixed-point
      *> numeric-edited item. T is character-1 and no other insertion
      *> symbol is written, so 12 is edited with the two characters of
      *> literal-1 in the place of T (§2023:13.18.40.5 GR3). T is the
      *> last symbol, a place that the precedence of 'es', that of a
      *> fixed currency symbol, allows in every reading
      *> (§2023:13.18.40.6).
      *> Fails if the entry is refused or the value is not edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMEDCH1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 99T EDITING T IS "::".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO E1
           DISPLAY "[" E1 "]"
           STOP RUN.
