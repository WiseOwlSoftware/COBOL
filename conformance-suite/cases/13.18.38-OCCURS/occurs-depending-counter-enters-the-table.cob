      *>--- conformance-case
      *> id: occurs-depending-counter-enters-the-table
      *> rules: [SR-13.18.38.3-20, 2014-SR-13.18.38.2-20,
      *>    2002-SR-13.16.36.2-18, 1985-SR-VI.5.8.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-counter-enters-the-table-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR20 (§2014:13.18.38.2 SR20, §2002:13.16.36.2
      *> SR18): "The data item defined by data-name-1 shall not occupy
      *> a byte position within the range of the first byte position
      *> defined by the data description entry containing the OCCURS
      *> clause and the last byte position defined by the record
      *> description entry containing that OCCURS clause."
      *> §1985:VI.5.8.3 SR7 says it of a character position. The range
      *> is the positions 5 to 7. N has the positions 4 and 5: it
      *> begins before the range and ends in it.
      *> Fails if only the first position of N is compared with the
      *> range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ocdinto.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  A PIC X(4).
<<         05  T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       01  R2.
           05  FILLER PIC X(3).
           05  N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
