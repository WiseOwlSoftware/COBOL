      *>--- conformance-case
      *> id: pb5924-level-01-area-b-85
      *> rules: [1985-SR-IV.7.4-p8, 1985-SR-IV.7.4-p7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-level-01-area-b-85-control
      *>---
      *> §1985:IV.7.4 p8: "data description entries that begin with
      *> level-number 01 or 77 must begin in area A"
      *> §1985:IV.7.4 p7: "the level-number begins in area A, followed
      *> by at least one space"
      *> The marked level-01 entry begins at position 12, in area B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV1B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<         01 G PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           STOP RUN.
