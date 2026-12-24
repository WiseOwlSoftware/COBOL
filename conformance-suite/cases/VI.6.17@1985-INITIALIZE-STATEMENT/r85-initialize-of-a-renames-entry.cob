      *>--- conformance-case
      *> id: r85-initialize-of-a-renames-entry
      *> rules: [1985-SR-VI.6.17.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.17.3 SR6: "The data description entry for the data
      *> item referenced by identifier-1 must not contain a RENAMES
      *> clause."
      *> X1 is described by a RENAMES clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C42.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4).
           05  A PIC X(4).
       66  X1 RENAMES N THRU A.
       PROCEDURE DIVISION.
       M.
           INITIALIZE X1.
           STOP RUN.
