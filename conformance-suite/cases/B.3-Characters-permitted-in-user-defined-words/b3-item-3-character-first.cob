*>--- conformance-case
*> id: b3-item-3-character-first
*> rules: [SR-B.3-3]
*> source-format: free
*> portable: unverified
*>---
      *> §2023:B.3 item 3: U+30FB KATAKANA MIDDLE DOT is permitted "except as the start or last character";
      *> here it is the start. The conforming control is b3_item_3_characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ・ABC PIC X VALUE "M".
       PROCEDURE DIVISION.
           DISPLAY "THE WORD".
           STOP RUN.
