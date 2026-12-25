      *>--- conformance-case
      *> id: second-report-first-entry-not-level-1
      *> rules: [SR-13.15.3-4, 2014-SR-13.15.2-4,
      *>    2002-SR-13.13.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: second-report-first-entry-not-level-1-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR4: "The first entry that follows a report
      *> description entry shall be a level 1 entry." The entry that
      *> follows the first RD is one. A level 02 entry follows the
      *> second RD. Fails if a level 1 entry anywhere before it in the
      *> report section is enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGDSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "rgdsec1.prt".
           SELECT PRT2 ASSIGN TO "rgdsec2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET1 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       RD  R2 PAGE LIMIT 30 LINES.
<<         02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       01  DET2 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
