      *>--- conformance-case
      *> id: pb5924-level-number-no-space-85
      *> rules: [1985-SR-IV.7.4-p6, 1985-SR-IV.7.4-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-level-number-no-space-85-control
      *>---
      *> §1985:IV.7.4 p6: "At least one space must separate a
      *> level-number from the word following the level-number"
      *> 05X has no space after the level-number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
<<         05X PIC X(3) VALUE "NOS".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           STOP RUN.
