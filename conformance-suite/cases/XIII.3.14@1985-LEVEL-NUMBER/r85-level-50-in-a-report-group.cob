      *>--- conformance-case
      *> id: r85-level-50-in-a-report-group
      *> rules: [1985-SR-XIII.3.14.3-2, 2002-SR-13.16.31.2-4,
      *>    2014-SR-13.18.33.2-4, SR-13.18.33.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: level-77-in-a-report-group-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.14.3 SR2: "Data description entries subordinate to
      *> an RD entry must have level-numbers 01 through 49 only." (The
      *> later editions have the same rule: §2023:13.18.33.3 SR4.) The
      *> entry has level-number 50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H09.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
<<         50  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
