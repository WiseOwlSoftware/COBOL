      *>--- conformance-case
      *> id: r85-renames-before-the-last-entry
      *> rules: [1985-SR-VI.5.11.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.11.3 SR2: "All RENAMES entries referring to data
      *> items within a given logical record must immediately follow
      *> the last data description entry of the associated record
      *> description entry."
      *> The entry of B, of the same record, follows the RENAMES entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2).
       66  X1 RENAMES A.
           05  B PIC X(2).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
