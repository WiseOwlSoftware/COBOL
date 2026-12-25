      *>--- conformance-case
      *> id: type-control-footing-of-another-report
      *> rules: [2002-SR-13.16.55.2-10, 2014-SR-13.18.57.2-10,
      *>    SR-13.18.57.3-10, 1985-SR-XIII.3.20.3-4]
      *> flag: {kind: syntax, at: {from: 85}, conflict: "the TYPE
      *>    clause names a data item that the CONTROL clause of its
      *>    report does not"}
      *> control: type-control-footing-of-another-report-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.3 SR4: the data-name of the TYPE clause "must
      *> be specified in the CONTROL clause of the corresponding report
      *> description entry." §2023:13.18.57.3 SR10: it "shall be the
      *> same as one of the operands of the CONTROL clause of the
      *> corresponding report description entry."
      *> K2 is a control, but of the report R2; the control footing is
      *> a group of R1, whose control is K1. Fails if the name is
      *> looked for among the controls of all reports.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022D.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  K1 PIC X VALUE "A".
       01  K2 PIC X VALUE "B".
       REPORT SECTION.
<<     RD  R1 CONTROL IS K1.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
<<     01  TYPE CF K2 LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R2 CONTROL IS K2.
       01  D2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF K2 LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
