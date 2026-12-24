      *>--- conformance-case
      *> id: r85-occurs-at-level-01
      *> rules: [1985-SR-VI.5.8.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR1: "The OCCURS clause must not be specified
      *> in a data description entry that: a. Has a level-number of 01,
      *> 66, 77, or 88, or b. Has a variable occurrence data item
      *> subordinate to it."
      *> A is a level 01 entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X OCCURS 3.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
