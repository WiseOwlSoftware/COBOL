      *>--- conformance-case
      *> id: c13d-rgd-first-entry-not-level-1
      *> rules: [SR-13.15.3-4, 2014-SR-13.15.2-4, 2002-SR-13.13.2-4,
      *>    1985-SR-XIII.3.9.3-4, GR-13.8.5-p1, 2014-GR-13.8.4-p1,
      *>    SR-13.8.5-p2, 2014-SR-13.8.4-p2, 2002-SR-13.7.4-p2,
      *>    2002-GR-13.7.4-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "the first entry
      *>    of the report group has a level-number other than 1, which
      *>    the source text shows"}
      *> control: c13d-rgd-first-entry-not-level-1-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR4: the first entry that follows a report
      *> description entry shall be a level 1 entry. A level 02 entry
      *> follows the RD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D454.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d454.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
<<         02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
