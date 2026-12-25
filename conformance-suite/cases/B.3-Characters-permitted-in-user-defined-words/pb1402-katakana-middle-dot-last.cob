*>--- conformance-case
*> id: pb1402-katakana-middle-dot-last
*> rules: [SR-B.3-3, SR-B.3-p256]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "a word and the places of its characters are in the source
*>    text"}
*> control: b3_item_3_characters
*> requires: [A.4.6]
*> source-format: free
*>---
      *> Annex B.3 item 3 (kb/Work PB1402): from COBOL 2023 U+30FB KATAKANA MIDDLE DOT is permitted only inside
      *> a word, neither first nor last (Annex E.2 item 4) - before 2023 it could end one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1402N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ABC・ PIC X VALUE "M".  *> <<
       PROCEDURE DIVISION.
           DISPLAY "THE WORD".
           STOP RUN.
