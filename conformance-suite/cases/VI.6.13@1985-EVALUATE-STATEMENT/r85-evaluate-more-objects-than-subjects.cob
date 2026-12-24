      *>--- conformance-case
      *> id: r85-evaluate-more-objects-than-subjects
      *> rules: [1985-SR-VI.6.13.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.13.3 SR5: "The number of selection objects within
      *> each set of selection objects must be equal to the number of
      *> selection subjects."
      *> One selection subject, two selection objects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C36.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       M.
           EVALUATE A
               WHEN 1 ALSO 2 DISPLAY "M"
               WHEN OTHER DISPLAY "O"
           END-EVALUATE.
           STOP RUN.
