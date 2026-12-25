      *>--- conformance-case
      *> id: line-multiple-absolute-after-a-relative-in-the-middle
      *> rules: [2002-SR-13.16.33.2-10, 2014-SR-13.18.35.2-10,
      *>     SR-13.18.35.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-line-clause-paged-2002-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR10 "All absolute operands, if present, shall
      *> precede all relative operands, if present."
      *> The clause begins with an absolute operand, 6; the relative
      *> operand PLUS 1 stands before the absolute operand 9. The lines
      *> are 6, 7 and 9, so only their order in the clause is wrong. A
      *> compiler that looks at the first operand alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNMULTA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rlin.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL IS CX
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  TYPE RH.
           03  LINE 2.
               05  COLUMN 1 PIC X VALUE "A".
       01  TYPE PH.
           03  LINE 3.
               05  COLUMN 1 PIC X VALUE "A".
       01  TYPE CH CX OR PAGE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D1 TYPE DE.
           03  LINE 7.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 8.
               05  COLUMN 1 PIC X VALUE "A".
       01  D2 TYPE DE.
<<         03  LINE 6 PLUS 1 9.
               05  COLUMN 1 PIC X VALUE "A".
       01  D3 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D4 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D5 TYPE DE.
           03  LINE 14.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D6 TYPE DE.
           03  LINE 10.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 12.
               05  COLUMN 1 PIC X VALUE "A".
       01  TYPE PF.
           03  LINE 19.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
