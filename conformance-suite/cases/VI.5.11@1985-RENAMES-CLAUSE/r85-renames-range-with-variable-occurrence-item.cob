      *>--- conformance-case
      *> id: r85-renames-range-with-variable-occurrence-item
      *> rules: [1985-SR-VI.5.11.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.11.3 SR6: "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, can be
      *> variable occurrence data items."
      *> T, a variable occurrence data item, is within the range A THRU
      *> G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05  A PIC X(2).
           05  G.
               10  T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       66  X1 RENAMES A THRU G.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
