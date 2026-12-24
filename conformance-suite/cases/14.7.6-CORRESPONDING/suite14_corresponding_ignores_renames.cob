      *>--- conformance-case
      *> id: suite14_corresponding_ignores_renames
      *> rules: [GR-14.7.6-4, 2014-GR-14.7.5-4, 2002-GR-14.6.5-4,
      *>    1985-GR-VI.6.4.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.7.5 GR4: "Neither data item contains an OCCURS,
      *> REDEFINES, or RENAMES clause"
      *> R of D1 is described by a RENAMES clause, so it does not
      *> correspond to the elementary R of D2, and A does. In the second
      *> statement R of D4 is the one with RENAMES. A compiler that
      *> pairs the names moves 12 over RR, or ZZ over C5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WZG3RBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1.
          05 A PIC X VALUE "1".
          05 B PIC X VALUE "2".
       66 R RENAMES A OF D1 THRU B OF D1.
       01 D2.
          05 R PIC XX VALUE "RR".
          05 A PIC X VALUE "X".
       01 D3.
          05 R PIC XX VALUE "ZZ".
          05 C PIC X VALUE "C".
       01 D4.
          05 C PIC X VALUE "4".
          05 D PIC X VALUE "5".
       66 R RENAMES C OF D4 THRU D OF D4.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CORRESPONDING D1 TO D2
           DISPLAY D2
           MOVE CORRESPONDING D3 TO D4
           DISPLAY D4
           STOP RUN.
