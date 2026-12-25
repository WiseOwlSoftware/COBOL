      *>--- conformance-case
      *> id: occurs-of-a-report-group-at-level-01
      *> rules: [2002-SR-13.16.36.2-1, 2014-SR-13.18.38.2-1,
      *>    SR-13.18.38.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-of-a-report-group-at-level-01-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1 a) (§2014:13.18.38.2 SR1 a),
      *> §2002:13.16.36.2 SR1 a)), a rule of all formats: the OCCURS
      *> clause shall not be specified in an entry that has a
      *> level-number of 01. The marked entry is the level 01 entry of
      *> a report group (format 3). LINE PLUS 1 needs no STEP phrase.
      *> Fails if the marked line is accepted in silence: the rule is
      *> applied to a data item of level 01 and not to a report group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30ORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M30ORG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
<<     01  D TYPE DETAIL LINE PLUS 1 OCCURS 2 TIMES.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
