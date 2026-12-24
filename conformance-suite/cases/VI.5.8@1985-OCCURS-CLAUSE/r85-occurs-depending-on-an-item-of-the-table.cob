      *>--- conformance-case
      *> id: r85-occurs-depending-on-an-item-of-the-table
      *> rules: [1985-SR-VI.5.8.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR7: "In format 2, the data item defined by
      *> data-name-1 must not occupy a character position within the
      *> range of the first character position defined by the data
      *> description entry containing the OCCURS clause and the last
      *> character position defined by the record description entry
      *> containing that OCCURS clause."
      *> R1 and R2 are the two records of one file, which share its
      *> record area: N, data-name-1, occupies the first character
      *> position of the table T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C31.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "own85c31.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R1.
           05  T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       01  R2.
           05  N PIC 9.
       PROCEDURE DIVISION.
       M.
           STOP RUN.
