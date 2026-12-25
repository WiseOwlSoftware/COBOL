      *>--- conformance-case
      *> id: r85-report-select-not-first
      *> rules: [1985-SR-XIII.2.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-report-select-not-first-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.3 SR1: "The SELECT clause must be specified
      *> first in the file control entry." The ORGANIZATION clause
      *> stands before the SELECT clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RDF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         ORGANIZATION IS SEQUENTIAL SELECT PRT
               ASSIGN TO "R85RDF.RPT".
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
