      *>--- conformance-case
      *> id: 2014-SR-13_18_35_2-5-later-absolute
      *> rules: [2014-SR-13.18.35.2-5, 2002-SR-13.16.33.2-5,
      *>    SR-13.18.35.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-line-clause-unpaged-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.35.2 SR5 (§2002:13.16.33.2 SR5 and
      *> §2023:13.18.35.3 SR5 the same): "If the report is not divided
      *> into pages, all its LINE clauses shall be relative." R1 has
      *> no PAGE clause. Its first LINE clause is relative and the
      *> second absolute; each is subject to a PRESENT WHEN clause of
      *> its own (SR6 e). Fails if a compiler looks at the first LINE
      *> clause alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
           03  LINE PLUS 1 PRESENT WHEN WS-ON = 1.
               05  COLUMN 1 PIC X VALUE "A".
<<         03  LINE 6 PRESENT WHEN WS-ON = 2.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
