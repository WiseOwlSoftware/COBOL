      *>--- conformance-case
      *> id: r85-renames-through-a-subordinate-item
      *> rules: [1985-SR-VI.5.11.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.11.3 SR8: "Data-name-3, therefore, cannot be
      *> subordinate to data-name-2."
      *> A is subordinate to G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  G.
               10  A PIC X(2).
               10  B PIC X(2).
           05  C PIC X(2).
       66  X1 RENAMES G THRU A.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
