      *>--- conformance-case
      *> id: control-operand-with-an-occurs-clause
      *> rules: [SR-13.18.16.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: control-operand-with-an-occurs-clause-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.3 SR3: "Data-name-1 shall not be subject to any
      *> OCCURS clauses." The entry of CT itself has the OCCURS clause,
      *> no group above it has one, and the reference is written
      *> without a subscript. Fails if the compiler looks only for a
      *> subscript, or only at the entries above data-name-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLOWNOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "CTLOWNOC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  CG.
           05  CT PIC X(3) OCCURS 3 TIMES.
       REPORT SECTION.
<<     RD  R-1 CONTROL IS CT.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
