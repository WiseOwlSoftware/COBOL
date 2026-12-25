      *>--- conformance-case
      *> id: control-ref-mod-noninteger-literal
      *> rules: [SR-13.18.16.3-4, 2014-SR-13.18.16.2-4,
      *>    2002-SR-13.16.15.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: control-ref-mod-length-not-literal-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.3 SR4 (§2014:13.18.16.2 SR4,
      *> §2002:13.16.15.2 SR4): of a control that is reference
      *> modified "leftmost-position and length shall be integer
      *> literals". The leftmost position is the literal 1.5. Fails
      *> if any numeric literal is taken, and 1.5 cut to 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109C03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M109C03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  CX PIC X(6) VALUE SPACES.
       REPORT SECTION.
<<     RD  R-1 CONTROL IS CX(1.5:2).
       01  DET-A TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
