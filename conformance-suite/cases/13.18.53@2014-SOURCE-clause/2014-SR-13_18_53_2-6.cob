      *>--- conformance-case
      *> id: 2014-SR-13_18_53_2-6
      *> rules: [2014-SR-13.18.53.2-6, SR-13.18.53.3-6,
      *>    2002-SR-13.16.51.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_53_2-6-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.53.2 SR6 (§2023:13.18.53.3 SR6, §2002:13.16.51.2
      *> SR6): "the number of operands of the SOURCE clause shall be
      *> equal to the number of repetitions of the repeating entry or
      *> the same number multiplied by the number of repetitions of any
      *> number of successive repeating entries at higher levels than
      *> the repeating entry."
      *> The entry has 2 repetitions, the entry above it 3 and the one
      *> above that 2, so 2, 6 and 12 operands are allowed. Four are 2
      *> times 2 and leave out the level between, so the entries
      *> multiplied in are not successive. The control has 2 operands.
      *> Fails if the repetitions of any higher level may be multiplied
      *> in.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D53SK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "d53sk.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "AAA".
       01  B PIC X(3) VALUE "BBB".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE.
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  GP OCCURS 3 TIMES STEP 8.
<<                 04 COLUMN 1 PIC XXX OCCURS 2 STEP 4 SOURCES A B A B.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "OK"
           STOP RUN.
