      *>--- conformance-case
      *> id: pb5924-pic-single-plus-85
      *> rules: [1985-SR-VI.5.9.6-p2, 1985-GR-VI.5.9.4-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: pb5924-pic-single-plus-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.6 p2: "At least one of the symbols 'A', 'X', 'Z',
      *> '9', or '*' or at least two occurrences of one of the symbols
      *> '+', '-', or 'cs' must be present in a PICTURE
      *> character-string."
      *> One plus sign stands alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59248.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC +.
       PROCEDURE DIVISION.
       P1.
           MOVE 7 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
