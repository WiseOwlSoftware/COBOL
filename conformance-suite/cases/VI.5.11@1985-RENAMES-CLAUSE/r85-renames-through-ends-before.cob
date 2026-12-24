      *>--- conformance-case
      *> id: r85-renames-through-ends-before
      *> rules: [1985-SR-VI.5.11.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.11.3 SR8: "The end of the area described by
      *> data-name-3 must be to the right of the end of the area
      *> described by data-name-2."
      *> B redefines the first two of the four characters of A, so its
      *> end is to the left of the end of A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(4).
           05  B REDEFINES A PIC X(2).
           05  C PIC X(2).
       66  X1 RENAMES A THRU B.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
