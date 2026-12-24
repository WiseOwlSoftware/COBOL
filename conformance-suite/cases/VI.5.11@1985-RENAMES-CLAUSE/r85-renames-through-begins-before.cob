      *>--- conformance-case
      *> id: r85-renames-through-begins-before
      *> rules: [1985-SR-VI.5.11.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.11.3 SR8: "The beginning of the area described by
      *> data-name-3 must not be to the left of the beginning of the
      *> area described by data-name-2."
      *> The group G, data-name-3, begins to the left of B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  G.
               10  A PIC X(2).
               10  B PIC X(2).
           05  C PIC X(2).
       66  X1 RENAMES B THRU G.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
