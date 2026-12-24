      *>--- conformance-case
      *> id: r85-usage-on-a-level-66-entry
      *> rules: [1985-SR-VI.5.14.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.14.3 SR1: "The USAGE clause may be written in any
      *> data description entry with a level-number other than 66 or
      *> 88."
      *> The level 66 entry has a USAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2).
           05  B PIC X(2).
       66  X1 RENAMES A THRU B USAGE DISPLAY.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
