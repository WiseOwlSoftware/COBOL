      *>--- conformance-case
      *> id: level-01-no-space-85
      *> rules: [1985-SR-IV.7.4-p7, 1985-SR-IV.7.4-p6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: level-01-no-space-85-control
      *>---
      *> §1985:IV.7.4 p7: "the level-number begins in area A, followed
      *> by at least one space"
      *> The level-number 01 begins in area A and no space follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01G PIC X(3) VALUE "NOS".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           STOP RUN.
