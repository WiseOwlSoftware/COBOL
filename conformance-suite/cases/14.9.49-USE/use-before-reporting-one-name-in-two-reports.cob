      *>--- conformance-case
      *> id: use-before-reporting-one-name-in-two-reports
      *> rules: [SR-14.9.49.3-9, 2014-SR-14.9.45.2-9,
      *>    2002-SR-14.8.45.2-9, 1985-SR-XIII.4.9.3-2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.3 SR9: "The same identifier-1 shall not appear in
      *> more than one USE BEFORE REPORTING statement within the same
      *> procedure division." (§2014:14.9.45.2 SR9, §2002:14.8.45.2 SR9
      *> and §1985:XIII.4.9.3 SR2 the same.) DET-A OF R-A and DET-A OF
      *> R-B are two identifiers for two report groups, so the two USE
      *> statements are legal. Each procedure is executed before its own
      *> group: HOOK B for the first GENERATE statement, HOOK A for the
      *> second.
      *> Fails if the data-names are compared without their qualifiers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7USETWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "P7USETWA.TXT".
           SELECT RB ASSIGN TO "P7USETWB.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RA REPORT IS R-A.
       FD  RB REPORT IS R-B.
       REPORT SECTION.
       RD  R-A PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       RD  R-B PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       HOOK-A SECTION.
           USE BEFORE REPORTING DET-A OF R-A.
       HOOK-A-P.
           DISPLAY "HOOK A".
       HOOK-B SECTION.
           USE BEFORE REPORTING DET-A OF R-B.
       HOOK-B-P.
           DISPLAY "HOOK B".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RA RB.
           INITIATE R-A R-B.
           GENERATE DET-A OF R-B.
           GENERATE DET-A OF R-A.
           TERMINATE R-A R-B.
           CLOSE RA RB.
           STOP RUN.
