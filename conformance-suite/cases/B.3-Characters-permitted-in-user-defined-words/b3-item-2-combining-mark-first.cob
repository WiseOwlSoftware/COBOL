      *>--- conformance-case
      *> id: b3-item-2-combining-mark-first
      *> rules: [SR-B.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: b3-item-2-combining-mark-first-control
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2023:B.3 item 2: "The following characters are permitted in a
      *> user-defined word except as the start character." U+0301
      *> COMBINING ACUTE ACCENT is one of them (Inherited, 0300-036F)
      *> and starts the marked data-name. It is a mark, where
      *> b3-item-2-character-first has a digit. Fails if the program is
      *> accepted with no diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3MARKF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ́BAC PIC X VALUE "M".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
