      *>--- conformance-case
      *> id: c13d-rgd-group-indicate-present-when
      *> rules: [SR-13.15.3-17, 2014-SR-13.15.2-17,
      *>     2002-SR-13.13.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-rgd-group-indicate-present-when-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR17: the GROUP INDICATE clause shall not be
      *> specified in an entry with the PRESENT WHEN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D467.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d467.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X VALUE "A" GROUP INDICATE
                       PRESENT WHEN N > 0.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
