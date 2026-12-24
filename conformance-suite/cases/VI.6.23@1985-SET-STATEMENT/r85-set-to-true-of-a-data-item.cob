      *>--- conformance-case
      *> id: r85-set-to-true-of-a-data-item
      *> rules: [1985-SR-VI.6.23.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.23.3 SR6: "Condition-name-1 must be associated with
      *> a conditional variable."
      *> W is a data item and no condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C54.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9.
       PROCEDURE DIVISION.
       M.
           SET W TO TRUE.
           STOP RUN.
