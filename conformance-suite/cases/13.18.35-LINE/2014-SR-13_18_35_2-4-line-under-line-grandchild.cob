      *>--- conformance-case
      *> id: 2014-SR-13_18_35_2-4-line-under-line-grandchild
      *> rules: [2014-SR-13.18.35.2-4, 2002-SR-13.16.33.2-4,
      *>    SR-13.18.35.3-4,
      *>    2002-SR-13.13.2-8, 2014-SR-13.15.2-8, SR-13.15.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_35_2-4-line-under-line-grandchild-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.35.2 SR4 (§2002:13.16.33.2 SR4 and
      *> §2023:13.18.35.3 SR4 the same): "Within a given report group
      *> description entry, an entry that contains a LINE clause shall
      *> not have a subordinate entry that also contains a LINE
      *> clause." LINE PLUS 1 is two levels below LINE 3; the entry
      *> between them has no such clause. Fails if a compiler looks at
      *> the immediate superior alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHAPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       01  W2 PIC 9 VALUE 0.
       01  N PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE.
           03  LINE 3.
               05  G1.
<<                 07  LINE PLUS 1.
                       09  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
