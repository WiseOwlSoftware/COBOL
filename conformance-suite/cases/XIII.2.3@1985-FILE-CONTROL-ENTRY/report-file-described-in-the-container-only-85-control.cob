      *>--- conformance-case
      *> id: report-file-described-in-the-container-only-85-control
      *> rules: [1985-SR-XIII.2.3.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.3 SR2: "Each report file specified in the SELECT
      *> clause must have a file description entry containing a REPORT
      *> clause in the Data Division of the same program." The
      *> containing program and the contained one each select and
      *> describe a report file PRT. The control of
      *> report-file-described-in-the-container-only-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85NQO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85NQ.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT IS GLOBAL REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       OUTER-P.
           CALL "R85NQI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85NQI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85NQ.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RP2.
       REPORT SECTION.
       RD  RP2.
       01  DE2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM R85NQI.
       END PROGRAM R85NQO.
