      *>--- conformance-case
      *> id: r02-use-before-reporting-group-twice
      *> rules: [2002-SR-14.8.45.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR9: "Identifier-1 shall reference a report
      *> group. The same identifier-1 shall not appear in more than one
      *> USE BEFORE REPORTING statement within the same procedure
      *> division."
      *> Two USE statements name the group D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02UB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "own02ub".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF
           REPORT IS R.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 7.
       REPORT SECTION.
       RD  R.
       01  D TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE BEFORE REPORTING D.
       P1.
           ADD 1 TO N.
       S2 SECTION.
           USE BEFORE REPORTING D.
       P2.
           ADD 2 TO N.
       END DECLARATIVES.
       M SECTION.
       M1.
           STOP RUN.
