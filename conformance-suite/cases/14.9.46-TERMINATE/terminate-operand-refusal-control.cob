      *>--- conformance-case
      *> id: terminate-operand-refusal-control
      *> rules: [SR-14.9.46.3-1, 2014-SR-14.9.42.2-1,
      *>     2002-SR-14.8.42.2-1, 1985-SR-XIII.4.7.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The legal twin of a TERMINATE whose operand is no report:
      *> report-name-1 is defined by a report description entry in the
      *> report section (ISO 14.9.46.3 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4TRMOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "C4TRMOK.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RFILE REPORT IS R-A.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RFILE.
           INITIATE R-A.
           TERMINATE R-A.
           CLOSE RFILE.
           DISPLAY "OK".
           STOP RUN.
