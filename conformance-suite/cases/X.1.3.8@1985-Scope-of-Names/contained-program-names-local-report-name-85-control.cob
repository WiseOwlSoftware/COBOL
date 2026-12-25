      *>--- conformance-case
      *> id: contained-program-names-local-report-name-85-control
      *> rules: [1985-SR-X.1.3.8.2-p1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of contained-program-names-local-report-name-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCPOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "XLCPO.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "O".
       PROCEDURE DIVISION.
       P-1.
           CALL "XLCPI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "XLCPI.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  FB REPORT IS R2.
       REPORT SECTION.
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "I".
       PROCEDURE DIVISION.
       I-1.
           DISPLAY "INNER".
           EXIT PROGRAM.
       I-2.
           INITIATE R2.
       END PROGRAM XLCPI.
       END PROGRAM XLCPOC.
