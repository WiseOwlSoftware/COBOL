      *>--- conformance-case
      *> id: r85-renames-of-a-level-01-entry
      *> rules: [1985-SR-VI.5.11.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.11.3 SR4: "A 66 level entry cannot rename another
      *> 66 level entry nor can it rename a 77, 88, or 01 level entry."
      *> R is a level 01 entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2).
       66  X1 RENAMES R.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
