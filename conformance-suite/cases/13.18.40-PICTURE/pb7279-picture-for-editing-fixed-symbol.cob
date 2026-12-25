*>--- conformance-case
*> id: pb7279-picture-for-editing-fixed-symbol
*> rules: [SR-13.18.40.3-12]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb528_picture_editing_transparency_2023
*> source-format: free
*>---
      *> kb/Work PB7279. ISO 13.18.40.3 SR12: "If literal-1 is specified, character-1 is a fixed editing sign
      *> control symbol. If the FOR phrase is specified, character-1 is an extended editing sign control symbol
      *> ... and the following rules apply", among them b): "Character-string-1 shall contain character-1 and
      *> only the symbols '9', '.', the currency symbol, 'P', 'V', or 'Z'." EDITING T IS ":" makes T a fixed
      *> editing sign control symbol, which is not on that list, so the picture of FA breaks SR12b. SR25 admits a
      *> second EXTENDED symbol (pb528_picture_editing_transparency_2023, N03), not a fixed one. The EDITING phrase
      *> is a COBOL-2023 element, so the refusal is asked at 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7279FORFIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FA PIC LLTLL9 EDITING L FOR NEGATIVE IS "-" POSITIVE IS "+" EDITING T IS ":". *> <<
       PROCEDURE DIVISION.
       MAIN.
           MOVE -555 TO FA
           DISPLAY "[" FA "]"
           STOP RUN.
