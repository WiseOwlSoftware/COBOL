      *>--- conformance-case
      *> id: level-number-50-85
      *> rules: [1985-SR-IV.7.4-p6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: level-number-50-85-control
      *>---
      *> §1985:IV.7.4 p6: "A level-number has a value taken from the set
      *> of values 01, 02, ... , 49, 66, 77, 88"
      *> 50 is in no part of the set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV50.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1.
<<           50 G2 PIC X(3) VALUE "FTY".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G2.
           STOP RUN.
