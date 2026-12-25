      *>--- conformance-case
      *> id: 2014-SR-13_18_35_2-9-later-absolute
      *> rules: [2014-SR-13.18.35.2-9, 2002-SR-13.16.33.2-9,
      *>    SR-13.18.35.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_35_2-9-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.35.2 SR9 (§2002:13.16.33.2 SR9 and
      *> §2023:13.18.35.3 SR9 the same): "If the current report group
      *> is a control heading with the OR PAGE phrase, all the LINE
      *> clauses in the report group description shall be relative."
      *> The first LINE clause of CH1 is relative and the second
      *> absolute; each is subject to a PRESENT WHEN clause of its own
      *> (SR6 e). Fails if a compiler looks at the first LINE clause
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N9A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL IS CX PAGE LIMIT IS 20 LINES.
       01  CH1 TYPE CH CX OR PAGE.
           03  LINE PLUS 1 PRESENT WHEN CX = "A".
               05  COLUMN 1 PIC X VALUE "H".
<<         03  LINE 6 PRESENT WHEN CX = "B".
               05  COLUMN 1 PIC X VALUE "I".
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
