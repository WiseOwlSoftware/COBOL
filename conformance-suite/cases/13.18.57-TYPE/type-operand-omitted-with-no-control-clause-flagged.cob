      *>--- conformance-case
      *> id: type-operand-omitted-with-no-control-clause-flagged
      *> rules: [2002-SR-13.16.55.2-11, 2014-SR-13.18.57.2-11,
      *>    SR-13.18.57.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: type-operand-omitted-with-one-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR11 (§2014:13.18.57.2 SR11,
      *> §2002:13.16.55.2 SR11): the operand of CONTROL FOOTING "may be
      *> omitted only if the CONTROL clause in the corresponding report
      *> description entry contains exactly one operand." This report
      *> has no CONTROL clause. The marked line holds both entries that
      *> the rule relates. Fails if the omission is refused only beside
      *> two operands or more.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYNOCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYNOCTL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
<<     RD  R1. 01 TYPE CF LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
