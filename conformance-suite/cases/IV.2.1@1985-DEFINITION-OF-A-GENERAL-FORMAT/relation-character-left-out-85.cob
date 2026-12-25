      *>--- conformance-case
      *> id: relation-character-left-out-85
      *> rules: [1985-SR-IV.2.1.7-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-special-char-word-refused-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.2.1.7 p1: the special character words "when appearing
      *> in formats, although not underlined, are required when such
      *> portions of the formats are used". The relation condition of
      *> the marked line has its two operands and no relation character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE X = 1 + 2.
<<         IF X 3 DISPLAY "OK".
           STOP RUN.
