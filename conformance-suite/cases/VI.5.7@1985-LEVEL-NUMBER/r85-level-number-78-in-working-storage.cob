      *>--- conformance-case
      *> id: r85-level-number-78-in-working-storage
      *> rules: [1985-SR-VI.5.7.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.7.3 SR3: "Data description entries in the
      *> Working-Storage Section and Linkage Section must have
      *> level-numbers 01 through 49, 66, 77, or 88."
      *> The level-number of K is 78.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C24.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(20).
       78  K VALUE 5.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
