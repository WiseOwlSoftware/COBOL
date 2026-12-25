      *>--- conformance-case
      *> id: initiate-second-operand-not-a-report
      *> rules: [SR-14.9.21.3-1, 2014-SR-14.9.20.2-1,
      *>     2002-SR-14.8.20.2-1, 1985-SR-XIII.4.4.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: terminate-operand-refusal-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.21.3 SR1: "Report-name-1 shall be defined by a report
      *> description entry in the report section." The marked line
      *> breaks it: W, the second operand, is a working-storage item.
      *> Fails if only the first operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INI2OP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "INI2OP.RPT".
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
<<         INITIATE R-A W.
           TERMINATE R-A.
           CLOSE RFILE.
           DISPLAY "OK".
           STOP RUN.
