      *>--- conformance-case
      *> id: g2-generate-non-detail-group
      *> rules: [1985-SR-XIII.4.3.3-1, 2002-SR-14.8.15.2-1,
      *>    2014-SR-14.9.15.2-1, SR-14.9.16.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g2-generate-non-detail-group-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.16.3 (§2014:14.9.15.2, §2002:14.8.15.2) SR1
      *> (§1985:XIII 4.3.3 SR1): data-name-1 shall name a detail report
      *> group. PH-A is a page heading. The control generates the
      *> detail. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GEN02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "G2GEN02.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 4.
       REPORT SECTION.
       RD R1
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 PH-A TYPE PH LINE 1.
          02 COLUMN 1 PIC X(2) VALUE "PH".
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
<<         GENERATE PH-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
