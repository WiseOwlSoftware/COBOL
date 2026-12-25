      *>--- conformance-case
      *> id: b3-item-2-character-first
      *> rules: [SR-B.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: b3-item-2-character-first-control
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2023:B.3 item 2: "The following characters are permitted in a
      *> user-defined word except as the start character." U+0967
      *> DEVANAGARI DIGIT ONE is one of them and starts the marked
      *> data-name. Fails if the program is accepted with no diagnostic
      *> at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3FIRSTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 १ABC PIC X VALUE "M".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
