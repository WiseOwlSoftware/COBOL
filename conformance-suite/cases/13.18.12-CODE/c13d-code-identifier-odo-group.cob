      *>--- conformance-case
      *> id: c13d-code-identifier-odo-group
      *> rules: [SR-13.18.12.3-2, 2014-SR-13.18.12.2-2,
      *>     2002-SR-13.16.12.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-code-identifier-odo-group-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.3 SR2: identifier-1 shall not be an
      *> occurs-depending group item (§2002:13.16.12.2 SR2 excludes a
      *> variable-length data item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D523.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d523.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  G.
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       01  X PIC XX VALUE "AB".
       REPORT SECTION.
<<     RD  R1 CODE IS G.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
