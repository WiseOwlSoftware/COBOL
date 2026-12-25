      *>--- conformance-case
      *> id: subtract-corresponding-receiving-reference-modified
      *> rules: [2002-SR-14.8.40.2-6, 2014-SR-14.9.40.2-6,
      *>    SR-14.9.44.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: subtract-corresponding-refusal-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.3 SR6 (§2014:14.9.40.2 SR6 and §2002:14.8.40.2
      *> SR6 the same for the groups they list): "Identifier-4 and
      *> identifier-5 shall be alphanumeric group items, national group
      *> items, variable-length groups, or strongly-typed group items
      *> and shall not be described with level-number 66." Identifier-5
      *> of the marked line is a reference-modified group: an
      *> elementary item (§2023:8.4.3.3.4). Fails if it is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SCRM.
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
<<         SUBTRACT CORRESPONDING G1 FROM G2 (1:2).
           MOVE A OF G2 TO PA.
           MOVE B OF G2 TO PB.
           DISPLAY PA " " PB.
           STOP RUN.
