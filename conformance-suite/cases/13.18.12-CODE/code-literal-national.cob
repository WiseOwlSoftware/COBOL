      *>--- conformance-case
      *> id: code-literal-national
      *> rules: [2002-SR-13.16.12.2-1, 2014-SR-13.18.12.2-1,
      *>    SR-13.18.12.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: code-literal-national-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.3 SR1 (§2014:13.18.12.2 SR1): "Literal-1 shall
      *> be an alphanumeric literal." (§2002:13.16.12.2 SR1 the same.)
      *> The literal of the CODE clause is a national literal. A
      *> compiler that refuses only a numeric literal accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODELNAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "codelnat.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
<<     RD  R1 CODE N"AB".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
