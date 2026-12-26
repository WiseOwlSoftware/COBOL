      *>--- conformance-case
      *> id: report-of-the-preceding-program-85
      *> rules: [1985-SR-XIII.3.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: report-of-the-preceding-program-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.3.3 SR1: "Each report-name specified in a
      *> REPORT clause must be the subject of a report description
      *> entry in the Report Section of the same program." The
      *> second program describes the report RPU and not RPT; the
      *> program before it, a separate one in the same source file,
      *> describes RPT. Fails if a compiler takes any report-name that
      *> it can find.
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
       RD  RPT.
       01  DE-O TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "O".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM M607GRF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607GRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPI ASSIGN TO "M607GRG.TXT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  RPI REPORTS ARE RPU RPT.
       REPORT SECTION.
       RD  RPU.
       01  DE-U TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "U".
       PROCEDURE DIVISION.
       B-P.
           EXIT PROGRAM.
       END PROGRAM M607GRG.
