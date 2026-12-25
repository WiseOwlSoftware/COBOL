      *>--- conformance-case
      *> id: 2014-FMT-13_18_63_1
      *> rules: [SR-13.18.63.3-33, 2014-SR-13.18.63.2-28,
      *>    2002-SR-13.16.61.2-25, 2014-FMT-13.18.63.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-FMT-13_18_63_1-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR28 (§2002:13.16.61.2 SR25 and
      *> §2023:13.18.63.3 SR33 say the same): "Formats 3 and 5 may be
      *> specified only when the level-number of the subject of the
      *> entry is 88." Of the formats of the VALUE clause outside the
      *> report section, those that take more than one literal without
      *> a FROM phrase are formats 3 and 5.
      *> B has level 1 and a VALUE clause with two literals. Fails if
      *> only the THROUGH and FALSE phrases of format 3 are refused at
      *> another level than 88.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52L88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 B PIC X VALUE "A" "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
