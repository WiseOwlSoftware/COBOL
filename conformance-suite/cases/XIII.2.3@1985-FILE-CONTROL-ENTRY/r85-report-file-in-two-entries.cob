      *>--- conformance-case
      *> id: r85-report-file-in-two-entries
      *> rules: [1985-SR-XIII.2.3.3-2]
      *> flag: {kind: syntax, at: [85], conflict: "two file control
      *>    entries have the file-name PRT"}
      *> control: r85-report-file-in-two-entries-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.3 SR2: "Each report file described in the Data
      *> Division must be specified only once in the FILE-CONTROL
      *> paragraph." The report file PRT is the subject of two file
      *> control entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RAF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT PRT ASSIGN TO "R85RAF1.RPT".
<<         SELECT PRT ASSIGN TO "R85RAF2.RPT".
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
