      *>--- conformance-case
      *> id: r85-evaluate-item-subject-false-object
      *> rules: [1985-SR-VI.6.13.3-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-evaluate-item-subject-false-object-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.3 SR6b: "Condition-1, condition-2, or the words
      *> TRUE or FALSE appearing as a selection object must correspond
      *> to a conditional expression or the words TRUE or FALSE in the
      *> set of selection subjects."
      *> The subject X is a data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1.
       01  I PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
<<         EVALUATE X WHEN FALSE
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
