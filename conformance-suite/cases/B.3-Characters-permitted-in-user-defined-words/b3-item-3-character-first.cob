*>--- conformance-case
*> id: b3-item-3-character-first
*> rules: [SR-B.3-3, SR-B.3-p256]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "a word and the places of its characters are in the source
*>    text"}
*> control: b3_item_3_characters
*> requires: [A.4.6]
*> source-format: free
*>---
      *> §2023:B.3 item 3: U+30FB KATAKANA MIDDLE DOT is permitted "except as the start or last character";
      *> here it is the start. The conforming control is b3_item_3_characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ・ABC PIC X VALUE "M".  *> <<
       PROCEDURE DIVISION.
           DISPLAY "THE WORD".
           STOP RUN.
