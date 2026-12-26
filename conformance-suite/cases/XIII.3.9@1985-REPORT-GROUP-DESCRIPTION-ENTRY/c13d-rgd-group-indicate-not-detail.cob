      *>--- conformance-case
      *> id: c13d-rgd-group-indicate-not-detail
      *> rules: [1985-SR-XIII.3.9.3-10, 1985-SR-XIII.3.13.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-group-indicate-not-detail-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR10 a): GROUP INDICATE may appear only in a
      *> detail group. It is in a control footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D477.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d477.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
       01  TYPE CF FINAL.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X VALUE "B" GROUP INDICATE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
