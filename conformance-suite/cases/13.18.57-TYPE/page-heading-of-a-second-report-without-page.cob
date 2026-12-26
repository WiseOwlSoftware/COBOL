      *>--- conformance-case
      *> id: page-heading-of-a-second-report-without-page
      *> rules: [2002-SR-13.16.55.2-12, 2014-SR-13.18.57.2-12,
      *>    SR-13.18.57.3-12, 1985-SR-XIII.3.20.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: page-heading-of-a-second-report-without-page-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.3 SR3: "Page heading and page footing report
      *> groups may be specified only if a PAGE clause is specified in
      *> the corresponding report description entry."
      *> (§2002:13.16.55.2 SR12, §2014:13.18.57.2 SR12 and
      *> §2023:13.18.57.3 SR12 have the same rule.) The page heading
      *> belongs to R2, which has no PAGE clause; R1, the report
      *> before it, has one. Fails if one PAGE clause in the Report
      *> Section serves every report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203PH2F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "m12ph2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES FIRST DETAIL 3.
       01  DET-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       RD  R2.
<<     01  TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "H".
       01  DET-2 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
