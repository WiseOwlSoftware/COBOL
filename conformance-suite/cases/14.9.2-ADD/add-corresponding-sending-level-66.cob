      *>--- conformance-case
      *> id: add-corresponding-sending-level-66
      *> rules: [2002-SR-14.8.2.2-6, 2014-SR-14.9.2.2-6, SR-14.9.2.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: add-corresponding-sending-level-66-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.3 SR6 (§2014:14.9.2.2 SR6, §2002:14.8.2.2 SR6):
      *> identifier-4 and identifier-5 "shall not be described with
      *> level-number 66." The marked line breaks it for identifier-4,
      *> the sending group. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AC6S66.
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
          05 A PIC 9 VALUE 7.
          05 B PIC 9 VALUE 5.
       66 R2 RENAMES A OF G2 THRU B OF G2.
       01 PA PIC X.
       01 PB PIC X.
       PROCEDURE DIVISION.
       MAIN.
<<         ADD CORRESPONDING R1 TO G2.
           MOVE A OF G2 TO PA.
           MOVE B OF G2 TO PB.
           DISPLAY PA " " PB.
           STOP RUN.
