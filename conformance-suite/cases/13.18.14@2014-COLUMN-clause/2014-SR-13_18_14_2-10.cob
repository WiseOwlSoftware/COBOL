      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-10
      *> rules: [2014-SR-13.18.14.2-10, 2002-SR-13.16.14.2-10,
      *>    SR-13.18.14.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_14_2-10-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.2 SR10 (§2002:13.16.14.2 SR10, §2023:13.18.14.3
      *> SR10): "If more than one integer-1 or integer-2 operand is
      *> specified the clause is referred to as a multiple COLUMN
      *> clause and the following additional rules apply: a) No OCCURS
      *> clause shall be specified in the same entry."
      *> Both operands are integer-2, relative columns. A compiler that
      *> counts only the operands of integer-1 accepts the OCCURS
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLMOCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colmocc.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
<<         03  COLUMN PLUS 2 PLUS 3 PIC X VALUE "A" OCCURS 2 STEP 8.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
