      *>--- conformance-case
      *> id: r85-report-file-without-entry-control
      *> rules: [1985-SR-XIII.2.3.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.3 SR2: "Each report file described in the Data
      *> Division must be specified only once in the FILE-CONTROL
      *> paragraph." The program without the violation; the control of
      *> r85-report-file-without-entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RBC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RBC.RPT".
           SELECT PR2 ASSIGN TO "R85RBC2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       FD  PR2 REPORT IS RP2.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       RD  RP2.
       01  DE2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
