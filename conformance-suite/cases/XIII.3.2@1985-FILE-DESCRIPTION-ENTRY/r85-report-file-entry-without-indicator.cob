      *>--- conformance-case
      *> id: r85-report-file-entry-without-indicator
      *> rules: [1985-SR-XIII.3.2.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-report-file-entry-without-indicator-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.2.3 SR1: "The level indicator FD identifies the
      *> beginning of the file description entry for a report file and
      *> must precede the file-name of the report file." The entry of
      *> PRT has no level indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RGF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RGF.RPT".
       DATA DIVISION.
       FILE SECTION.
<<     PRT REPORT IS RPT.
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
