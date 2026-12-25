      *>--- conformance-case
      *> id: report-file-described-in-the-container-only-85
      *> rules: [1985-SR-XIII.2.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: report-file-described-in-the-container-only-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.3 SR2: "Each report file specified in the SELECT
      *> clause must have a file description entry containing a REPORT
      *> clause in the Data Division of the same program." The contained
      *> program selects PRT and does not describe it; the containing
      *> program has a report file PRT of its own, whose file
      *> description entry is global. A compiler that looks for the
      *> entry in the containing program as well accepts the contained
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85NPO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85NP.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT IS GLOBAL REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       OUTER-P.
           CALL "R85NPI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85NPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT PRT ASSIGN TO "R85NP.RPT".
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM R85NPI.
       END PROGRAM R85NPO.
