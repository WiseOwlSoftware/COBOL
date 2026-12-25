      *>--- conformance-case
      *> id: 2014-SR-13_18_1_2-1
      *> rules: [2014-SR-13.18.1.2-1, SR-13.18.1.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.1.2 SR1 (§2023:13.18.1.3 SR1): "The ALIGNED clause
      *> may be specified only for a bit group item or an elementary bit
      *> data item." BG is a bit group item.
      *> Fails if the clause is refused on every group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGSR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 F PIC 1 USAGE BIT.
          05 BG GROUP-USAGE BIT ALIGNED.
             10 B1 PIC 1(2).
       01  F-E PIC X.
       01  B1-E PIC X(2).
       PROCEDURE DIVISION.
           MOVE B"1" TO F
           MOVE B"11" TO B1
           MOVE F TO F-E
           MOVE B1 TO B1-E
           DISPLAY "F=" F-E " B1=" B1-E
           STOP RUN.
