      *>--- conformance-case
      *> id: r85-page-counter-of-two-reports-not-qualified
      *> rules: [1985-SR-IV.4.3.8.1-L2.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.1 SRL2.10: "PAGE-COUNTER must be qualified each
      *> time it is referenced in the Procedure Division if more than
      *> one report description entry is specified in the source
      *> program."
      *> The program has the reports R1 and R2, and the MOVE statement
      *> does not say whose PAGE-COUNTER it reads.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C58.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "own85c58.txt".
           SELECT P2 ASSIGN TO "own85d58.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1
           REPORT IS R1.
       FD  P2
           REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 0.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE N.
       RD  R2
           PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE N.
       PROCEDURE DIVISION.
       M.
           MOVE PAGE-COUNTER TO N.
           STOP RUN.
