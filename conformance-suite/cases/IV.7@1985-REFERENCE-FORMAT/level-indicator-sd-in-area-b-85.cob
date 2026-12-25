      *>--- conformance-case
      *> id: level-indicator-sd-in-area-b-85
      *> rules: [1985-SR-IV.7.4-p4]
      *> source-format: fixed
      *> requires: [A.4.11]
      *> flag: {kind: syntax, at: [85]}
      *> control: level-indicators-sd-rd-in-area-b-85-control
      *>---
      *> §1985:IV.7.4 p4: "In those entries that begin with a level
      *> indicator, the level indicator begins in area A". The level
      *> indicator SD of the marked line begins in area B.
      *> Fails in a compiler that checks the place of FD alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDAREAB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "LVLIND.TMP".
           SELECT SF ASSIGN TO "LVLINDW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
<<         SD  SF.
       01  SF-R PIC X.
       REPORT SECTION.
       RD  RP.
       01  DETL TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC XX VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
