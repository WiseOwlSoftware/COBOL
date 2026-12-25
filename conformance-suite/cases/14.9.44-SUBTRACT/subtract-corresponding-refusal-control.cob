      *>--- conformance-case
      *> id: subtract-corresponding-refusal-control
      *> rules: [SR-14.9.44.3-6, 2014-SR-14.9.40.2-6,
      *>     2002-SR-14.8.40.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal twin of the refused SUBTRACT CORRESPONDING operands:
      *> two groups that are neither a bit group nor described with
      *> level-number 66 (ISO 14.9.44.3 SR6). The pairs give 9 - 1 = 8
      *> and 8 - 2 = 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SUBCOK.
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
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE A OF G2 TO PA.
           MOVE B OF G2 TO PB.
           DISPLAY PA " " PB.
           STOP RUN.
