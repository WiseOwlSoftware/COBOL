*>--- conformance-case
*> id: b3-item-2-character-first
*> rules: [SR-B.3-2]
*> source-format: free
*> portable: unverified
*>---
      *> §2023:B.3 item 2: U+0967 DEVANAGARI DIGIT ONE is permitted in a user-defined word "except as the
      *> start character". The conforming control is b3_item_2_characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 १ABC PIC X VALUE "M".
       PROCEDURE DIVISION.
           DISPLAY "THE WORD".
           STOP RUN.
