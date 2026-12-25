      *>--- conformance-case
      *> id: key-word-misspelled-85
      *> rules: [1985-SR-IV.2.1.2-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-keyword-required-refused-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.2.1.2 p1: "Uppercase words, whether underlined or not,
      *> must be spelled correctly." The marked line writes TOO for TO,
      *> a key word of the MOVE statement (§1985:VI.6.19.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KW1SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       P1.
<<         MOVE 1 TOO X.
           DISPLAY X.
           STOP RUN.
