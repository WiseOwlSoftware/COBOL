      *>--- conformance-case
      *> id: r85-usage-on-a-level-88-entry
      *> rules: [1985-SR-VI.5.14.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.14.3 SR1: "The USAGE clause may be written in any
      *> data description entry with a level-number other than 66 or
      *> 88."
      *> The level 88 entry has a USAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3).
           88  C VALUE "ABC" USAGE DISPLAY.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
