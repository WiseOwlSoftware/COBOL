      *>--- conformance-case
      *> id: type-control-footing-of-no-control-85
      *> rules: [1985-SR-XIII.3.20.3-4]
      *> flag: {kind: syntax, at: [85], conflict: "the TYPE clause
      *>    names a data item that the CONTROL clause does not"}
      *> control: type-control-footing-of-no-control-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.3 SR4: "Data-name-1, data-name-2, and FINAL,
      *> if present, must be specified in the CONTROL clause of the
      *> corresponding report description entry."
      *> The type is CONTROL FOOTING, whose operand is data-name-2: CX
      *> is no operand of the CONTROL clause. The CONTROL HEADING and
      *> FINAL comply. Fails if the operand of a control heading and
      *> FINAL are checked, but not the data-name of a control footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPCFNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYPCFNC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       01  CY PIC X VALUE "B".
       REPORT SECTION.
<<     RD  R1 CONTROLS ARE FINAL CY.
       01  TYPE CH CY LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
<<     01  TYPE CF CX LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "X".
       01  TYPE CF FINAL LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
