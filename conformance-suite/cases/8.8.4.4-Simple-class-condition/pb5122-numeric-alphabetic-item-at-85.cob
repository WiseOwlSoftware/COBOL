      *>--- conformance-case
      *> id: pb5122-numeric-alphabetic-item-at-85
      *> rules: [1985-GR-VI.6.3.1.2-p5, SR-8.8.4.4.3-8]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: pb5122-numeric-alphabetic-item-at-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2: "The NUMERIC test cannot be used with an
      *> item whose data description describes the item as alphabetic
      *> or as a group item composed of elementary items whose data
      *> description indicates the presence of operational sign(s)."
      *> AL is alphabetic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AL PIC AAA VALUE "ABC".
       01  AN PIC XXX VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
<<         IF AL IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
