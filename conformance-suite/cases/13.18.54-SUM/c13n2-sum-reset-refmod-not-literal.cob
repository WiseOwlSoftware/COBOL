      *>--- conformance-case
      *> id: c13n2-sum-reset-refmod-not-literal
      *> rules: [SR-13.18.54.3-8, 2014-SR-13.18.54.2-8,
      *>    2002-SR-13.16.52.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-sum-reset-refmod-not-literal-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR8: "Data-name-3 may be qualified and
      *> reference-modified. Data-name-3 or FINAL shall be an operand of
      *> the CONTROL clause of the current report description. If
      *> data-name-3 is reference-modified, leftmost-position and length
      *> shall be integer literals. If the current report group is a
      *> control footing, its level of control shall be a lower level than
      *> that of data-name-3." (§2002:13.16.52.2 SR7 and §2014:13.18.54.2
      *> SR8 say the same.)
      *> This leg: the leftmost position of the reference modification is a
      *> data item, not an integer literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2C89F24F5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2sum.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX     PIC X(6) VALUE SPACES.
       01 CY     PIC X(3) VALUE SPACES.
       01 WS-SRC PIC 99 VALUE 7.
       01 WS-P   PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROLS ARE FINAL CX(1:3).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       01 TYPE CF CX(1:3) LINE PLUS 1.
<<        02 COLUMN 1 PIC 999 SUM WS-SRC RESET ON CX(WS-P:3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
