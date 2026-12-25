      *>--- conformance-case
      *> id: l1-type-cf-operand-omitted-final-plus-one
      *> rules: [2002-SR-13.16.55.2-11, 2014-SR-13.18.57.2-11,
      *>    SR-13.18.57.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: type-operand-omitted-with-one-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR11: "Following CONTROL HEADING or CONTROL
      *> FOOTING, data-name-1, data-name-2, or FINAL may be omitted only if
      *> the CONTROL clause in the corresponding report description entry
      *> contains exactly one operand."
      *> FINAL is an operand of the CONTROL clause (SR10: "Each data-name-1,
      *> data-name-2, and FINAL, if specified, shall be the same as one of
      *> the operands of the CONTROL clause"), so FINAL CX is two operands.
      *> The marked line holds both entries that the rule relates. Fails if
      *> the data-names alone are counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TCF2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "L1TCF2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
<<     RD  R1 CONTROL IS FINAL CX. 01 TYPE CF LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
