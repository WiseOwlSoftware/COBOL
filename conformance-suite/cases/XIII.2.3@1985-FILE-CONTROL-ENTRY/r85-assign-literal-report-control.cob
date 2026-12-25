      *>--- conformance-case
      *> id: r85-assign-literal-report-control
      *> rules: [1985-SR-XIII.2.3.3-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.3 SR3: "Literal-1 must be a nonnumeric literal
      *> and must not be a figurative constant." The program without
      *> the violation; the control of
      *> w85_pb7175_assign_figurative_report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85REC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85REC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
