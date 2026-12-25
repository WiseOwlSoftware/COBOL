      *>--- conformance-case
      *> id: r85-evaluate-fewer-objects-in-a-later-when
      *> rules: [1985-SR-VI.6.13.3-5]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the subjects and the second set of objects"}
      *> control: r85-evaluate-fewer-objects-in-a-later-when-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.3 SR5: "The number of selection objects within
      *> each set of selection objects must be equal to the number of
      *> selection subjects."
      *> The first WHEN phrase has two objects, as the subjects; the
      *> second has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVLW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       P1.
<<         EVALUATE A ALSO B
               WHEN 2 ALSO 9 DISPLAY "FIRST"
<<             WHEN 1 DISPLAY "SECOND"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
