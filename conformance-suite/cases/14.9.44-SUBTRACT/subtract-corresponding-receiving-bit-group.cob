      *>--- conformance-case
      *> id: subtract-corresponding-receiving-bit-group
      *> rules: [SR-14.9.44.3-6, 2014-SR-14.9.40.2-6,
      *>     2002-SR-14.8.40.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: subtract-corresponding-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.44.3 SR6: "Identifier-4 and identifier-5 shall be
      *> alphanumeric group items, national group items,
      *> variable-length groups, or strongly-typed group items and
      *> shall not be described with level-number 66." The marked line
      *> breaks it: identifier-5 is a bit group, which is none of the
      *> listed groups. Fails if only identifier-4 is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SUBCBR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EL PIC 9 VALUE 1.
       01 G1.
          05 A PIC 9 VALUE 1.
          05 B PIC 9 VALUE 2.
       66 R1 RENAMES A OF G1 THRU B OF G1.
       01 BG GROUP-USAGE BIT.
          05 A PIC 1(4).
       01 G2.
          05 A PIC 9 VALUE 9.
          05 B PIC 9 VALUE 8.
       66 R2 RENAMES A OF G2 THRU B OF G2.
       01 PA PIC X.
       01 PB PIC X.
       PROCEDURE DIVISION.
       MAIN.
<<         SUBTRACT CORRESPONDING G1 FROM BG.
           MOVE A OF G2 TO PA.
           MOVE B OF G2 TO PB.
           DISPLAY PA " " PB.
           STOP RUN.
