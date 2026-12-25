      *>--- conformance-case
      *> id: code-not-on-the-first-report
      *> rules: [SR-13.18.12.3-3, 2014-SR-13.18.12.2-3,
      *>    2002-SR-13.16.12.2-3, 1985-SR-XIII.3.6.3-2]
      *> flag: {kind: syntax, at: {from: 85}, conflict: "the CODE
      *>    clause of R2 and its absence in R1"}
      *> control: c13d-code-not-on-every-report-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.3 SR3: "If the CODE clause is specified for any
      *> report, it shall be specified for each report associated with
      *> the same report file."
      *> The second report of the file has the clause and the first has
      *> not. A compiler that takes the first report as the measure,
      *> and asks the clause of the others only when the first has it,
      *> accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEFRST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "codefrst.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       REPORT SECTION.
<<     RD  R1.
       01  D1 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
<<     RD  R2 CODE "BB".
       01  D2 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
