      *>--- conformance-case
      *> id: line-multiple-relative-with-occurs
      *> rules: [2002-SR-13.16.33.2-10, 2014-SR-13.18.35.2-10,
      *>    SR-13.18.35.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: line-multiple-relative-with-occurs-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR10 (§2014:13.18.35.2, §2002:13.16.33.2):
      *> "If more than one integer-1 or integer-2 operand is specified,
      *> the clause is referred to as a multiple LINE clause", and "An
      *> OCCURS clause shall not also be present in the same entry."
      *> The clause has two integer-2 operands and no integer-1. A
      *> compiler that counts the absolute operands only accepts the
      *> entry and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LMRELOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "lmreloc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DETAIL.
<<         03  LINE PLUS 1 PLUS 1 OCCURS 2 TIMES.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO L-E.
           DISPLAY "LAST LINE " L-E.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
