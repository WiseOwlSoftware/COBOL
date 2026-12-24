      *>--- conformance-case
      *> id: r85-occurs-depending-on-item-not-global
      *> rules: [1985-SR-VI.5.8.3-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR9: "If the OCCURS clause is specified in a
      *> data description entry subordinate to one containing the
      *> GLOBAL clause, data-name-1, if specified, must be a global
      *> name and must reference a data item which is described in the
      *> same Data Division."
      *> N is not a global name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C33.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  G GLOBAL.
           05  T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
