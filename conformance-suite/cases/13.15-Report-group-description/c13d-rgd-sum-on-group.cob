      *>--- conformance-case
      *> id: c13d-rgd-sum-on-group
      *> rules: [SR-13.15.3-11, 2014-SR-13.15.2-11,
      *>     2002-SR-13.13.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-rgd-sum-on-group-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR11: the SUM clause may be written only in an
      *> elementary entry. A group entry of a control footing has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D470.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d470.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  TYPE CF FINAL.
<<         02  LINE PLUS 1 SUM N.
               03  COLUMN 5 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
