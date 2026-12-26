      *>--- conformance-case
      *> id: report-of-the-preceding-program-85-control
      *> rules: [1985-SR-XIII.3.3.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of report-of-the-preceding-program-85: the second
      *> program has a report description entry of its own for each of
      *> its two report-names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607GRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPO ASSIGN TO "M607GRC.TXT".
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
       END PROGRAM M607GRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607GRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPI ASSIGN TO "M607GRD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPI REPORTS ARE RPU RPT.
       REPORT SECTION.
       RD  RPU.
       01  DE-U TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "U".
       RD  RPT.
       01  DE-I TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "I".
       PROCEDURE DIVISION.
       B-P.
           EXIT PROGRAM.
       END PROGRAM M607GRD.
