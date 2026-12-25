      *>--- conformance-case
      *> id: l1-generate-report-name-no-control
      *> rules: [1985-SR-XIII.4.3.3-2, 2002-SR-14.8.15.2-2,
      *>    2014-SR-14.9.15.2-2, SR-14.9.16.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: l1-generate-report-name-no-control-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.16.3 (§2014:14.9.15.2, §2002:14.8.15.2) SR2
      *> (§1985:XIII 4.3.3 SR2a): report-name-1 may be used only if the
      *> report description entry contains a CONTROL clause. L1GNR has
      *> none. The control writes CONTROL IS FINAL. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1GNRNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "L1GNRNC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS L1GNR.
       REPORT SECTION.
       RD  L1GNR PAGE LIMIT 20 LINES.
       01  L1GNR-D TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "DLINE".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE L1GNR.
           GENERATE L1GNR-D.
<<         GENERATE L1GNR.
           TERMINATE L1GNR.
           CLOSE PRT.
           STOP RUN.
