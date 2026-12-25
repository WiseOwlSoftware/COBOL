      *>--- conformance-case
      *> id: pb5924-pic-single-cs-85
      *> rules: [1985-SR-VI.5.9.6-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-pic-single-cs-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.6 p2: "At least one of the symbols 'A', 'X', 'Z',
      *> '9', or '*' or at least two occurrences of one of the symbols
      *> '+', '-', or 'cs' must be present in a PICTURE
      *> character-string."
      *> $B holds none of A X Z 9 * and only one currency symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59249.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC $B.
       PROCEDURE DIVISION.
       P1.
           MOVE 7 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
