      *>--- conformance-case
      *> id: sum-reset-refmod-length-not-literal
      *> rules: [2002-SR-13.16.52.2-7, 2014-SR-13.18.54.2-8,
      *>    SR-13.18.54.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-sum-reset-refmod-not-literal-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR8 (§2002:13.16.52.2 SR7, §2014:13.18.54.2
      *> SR8): "If data-name-3 is reference-modified, leftmost-position
      *> and length shall be integer literals." The length is a data
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMRSTLN.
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
<<        02 COLUMN 1 PIC 999 SUM WS-SRC RESET ON CX(1:WS-P).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
