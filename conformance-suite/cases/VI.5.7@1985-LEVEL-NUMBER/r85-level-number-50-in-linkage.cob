      *>--- conformance-case
      *> id: r85-level-number-50-in-linkage
      *> rules: [1985-SR-VI.5.7.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.7.3 SR3: "Data description entries in the
      *> Working-Storage Section and Linkage Section must have
      *> level-numbers 01 through 49, 66, 77, or 88."
      *> The level-number of B, in the Linkage Section, is 50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C25.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R.
           05  A.
               50  B PIC X.
       PROCEDURE DIVISION USING R.
       M.
           EXIT PROGRAM.
