      *>--- conformance-case
      *> id: level-indicator-in-area-b-85
      *> rules: [1985-SR-IV.7.4-p4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: level-indicator-in-area-b-85-control
      *>---
      *> §1985:IV.7.4 p4: "In those entries that begin with a level
      *> indicator, the level indicator begins in area A". The level
      *> indicator FD of the marked line begins in area B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDAREAB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FDAREAB.TMP".
       DATA DIVISION.
       FILE SECTION.
<<         FD  F1.
       01  F1-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
