      *>--- conformance-case
      *> id: control-ref-mod-position-not-integer
      *> rules: [2002-SR-13.16.15.2-4, 2014-SR-13.18.16.2-4,
      *>    SR-13.18.16.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: control-ref-mod-length-not-literal-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.3 SR4 (§2002:13.16.15.2 SR4, §2014:13.18.16.2
      *> SR4), data-name-1 of the CONTROL clause: "If it is,
      *> leftmost-position and length shall be integer literals."
      *> The leftmost-position is a literal and not an integer. No other
      *> syntax rule refuses it: a reference modifier may be any
      *> arithmetic expression. A compiler that asks only for a
      *> literal accepts the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLRMPNI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctlrmpni.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  CX PIC X(6) VALUE SPACES.
       01  WS-N PIC 9 VALUE 1.
       REPORT SECTION.
<<     RD  R-1 CONTROL IS CX(1.5:2).
       01  DET-A TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
