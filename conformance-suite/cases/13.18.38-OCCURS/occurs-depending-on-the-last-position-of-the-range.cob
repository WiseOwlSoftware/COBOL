      *>--- conformance-case
      *> id: occurs-depending-on-the-last-position-of-the-range
      *> rules: [SR-13.18.38.3-20, 2014-SR-13.18.38.2-20,
      *>    2002-SR-13.16.36.2-18, 1985-SR-VI.5.8.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-on-the-last-position-of-the-range-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR7: "the data item defined by data-name-1 must
      *> not occupy a character position within the range of the first
      *> character position defined by the data description entry
      *> containing the OCCURS clause and the last character position
      *> defined by the record description entry containing that OCCURS
      *> clause" (the same in §2002:13.16.36.2 SR18, §2014:13.18.38.2
      *> SR20 and §2023:13.18.38.3 SR20). A has the positions 1 to 4 and
      *> T the positions 5 to 7. N, in the second record of the file,
      *> has position 7, the last of the range. Fails if only the first
      *> position of the table is held to the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOLAST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "odolastf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  A PIC X(4).
<<         05  T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       01  R2.
           05  FILLER PIC X(6).
           05  N PIC 9.
           05  M PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RANGE"
           STOP RUN.
