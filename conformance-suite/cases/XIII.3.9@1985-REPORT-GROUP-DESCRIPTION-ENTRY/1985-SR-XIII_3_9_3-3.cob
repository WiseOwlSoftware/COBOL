      *>--- conformance-case
      *> id: 1985-SR-XIII_3_9_3-3
      *> rules: [1985-SR-XIII.3.9.3-3, 2014-SR-13.15.2-3,
      *>    2014-SR-13.18.33.2-4]
      *> flag: {kind: syntax, at: [85, 2014]}
      *> control: 1985-SR-XIII_3_9_3-3-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR3: "In format 3 the level-number may be any
      *> integer from 02 to 49 inclusive"; §2014:13.15.2 SR3: "Level-
      *> number shall be any integer from 1 through 49". The printable
      *> entry has level 50, the first number past the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGLVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGLVL.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
<<             50  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
