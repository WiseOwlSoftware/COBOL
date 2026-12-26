      *>--- conformance-case
      *> id: l1-generate-report-name-no-control-ok
      *> rules: [1985-SR-XIII.4.3.3-2, 2002-SR-14.8.15.2-2,
      *>    2014-SR-14.9.15.2-2, SR-14.9.16.3-2, 2002-SR-14.8.15.2-4,
      *>    2002-SR-14.8.20.2-2, 2002-SR-14.8.42.2-2,
      *>    2014-SR-14.9.15.2-4, 2014-SR-14.9.20.2-2,
      *>    2014-SR-14.9.42.2-2, SR-14.9.16.3-4, SR-14.9.21.3-2,
      *>    SR-14.9.46.3-2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of l1-generate-report-name-no-control:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1GNRNC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "L1GNRNC-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS L1GNR.
       REPORT SECTION.
       RD  L1GNR CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  L1GNR-D TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "DLINE".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE L1GNR.
           GENERATE L1GNR-D.
           GENERATE L1GNR.
           TERMINATE L1GNR.
           CLOSE PRT.
           STOP RUN.
