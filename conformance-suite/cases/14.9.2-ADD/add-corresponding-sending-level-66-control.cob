      *>--- conformance-case
      *> id: add-corresponding-sending-level-66-control
      *> rules: [2002-SR-14.8.2.2-6, 2014-SR-14.9.2.2-6, SR-14.9.2.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of add-corresponding-sending-level-66: the group
      *> itself in place of its RENAMES item. 1 + 7 = 8 and 2 + 5 = 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AC6S66C.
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
           ADD CORRESPONDING G1 TO G2.
           MOVE A OF G2 TO PA.
           MOVE B OF G2 TO PB.
           DISPLAY PA " " PB.
           STOP RUN.
