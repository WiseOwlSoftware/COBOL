      *>--- conformance-case
      *> id: 1985-GR-VI_6_3_1_2-p6
      *> rules: [1985-GR-VI.6.3.1.2-p6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: 1985-GR-VI_6_3_1_2-p6-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2: "The ALPHABETIC test cannot be used with an
      *> item whose data description describes the item as numeric."
      *> U3 is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U3 PIC 9(3) VALUE 123.
       01  X3 PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P1.
<<         IF U3 IS ALPHABETIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
