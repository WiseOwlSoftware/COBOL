      *>--- conformance-case
      *> id: r85-next-page-twice-in-a-report-group
      *> rules: [1985-SR-XIII.3.15.3-6, 2002-SR-13.16.33.2-7,
      *>    2014-SR-13.18.35.2-7, SR-13.18.35.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-line-clause-paged-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR6: "Within a given report group description
      *> entry a NEXT PAGE phrase may appear only once and, if present,
      *> must be in the first LINE NUMBER clause in that report group
      *> description entry." (The later editions have the same rule:
      *> §2023:13.18.35.3 SR7.) The first LINE clause has the phrase and
      *> the second has it again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES HEADING 1 FIRST DETAIL 5
               LAST DETAIL 20 FOOTING 25.
       01  DE-1 TYPE DE.
           02  LINE 7 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "A".
<<         02  LINE 8 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
