      *>--- conformance-case
      *> id: r85-report-file-without-description
      *> rules: [1985-SR-XIII.2.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-report-file-without-description-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.3 SR2: "Each report file specified in the
      *> SELECT clause must have a file description entry containing a
      *> REPORT clause in the Data Division of the same program." PR2
      *> has a file control entry and no file description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RCF.RPT".
<<         SELECT PR2 ASSIGN TO "R85RCF2.RPT".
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
