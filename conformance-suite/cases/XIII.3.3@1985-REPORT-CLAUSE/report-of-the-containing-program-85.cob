      *>--- conformance-case
      *> id: report-of-the-containing-program-85
      *> rules: [1985-SR-XIII.3.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: report-of-the-containing-program-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.3.3 SR1: "Each report-name specified in a
      *> REPORT clause must be the subject of a report description
      *> entry in the Report Section of the same program." The
      *> report-name of the contained program is a global name of the
      *> program that contains it, and it has no report description
      *> entry of its own. Fails if a compiler takes any report-name
      *> that it can find.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607GRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPO ASSIGN TO "M607GRF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPO REPORT IS RPT.
       REPORT SECTION.
       RD  RPT GLOBAL.
       01  DE-O TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "O".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607GRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPI ASSIGN TO "M607GRG.TXT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  RPI REPORT IS RPT.
       PROCEDURE DIVISION.
       B-P.
           EXIT PROGRAM.
       END PROGRAM M607GRG.
       END PROGRAM M607GRF.
