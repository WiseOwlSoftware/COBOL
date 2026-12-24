      *>--- conformance-case
      *> id: r85-evaluate-fewer-objects-than-subjects
      *> rules: [1985-SR-VI.6.13.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.13.3 SR5: "The number of selection objects within
      *> each set of selection objects must be equal to the number of
      *> selection subjects."
      *> Two selection subjects, one selection object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C35.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       M.
           EVALUATE A ALSO B
               WHEN 1 DISPLAY "M"
               WHEN OTHER DISPLAY "O"
           END-EVALUATE.
           STOP RUN.
