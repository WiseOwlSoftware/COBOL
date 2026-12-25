      *>--- conformance-case
      *> id: apply-commit-later-linage-item-in-file-section
      *> rules: [SR-12.4.6.3.3-9]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: apply-commit-later-linage-item-in-file-section-control
      *> requires: [A.3-6, A.4.3, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.3 SR9: the "data-items specified in the linage
      *> or record clauses" of a file subject to the APPLY COMMIT
      *> clause "shall only be specified in the linkage,
      *> working-storage or local-storage sections". W-LINES, the first
      *> item of the LINAGE clause, stands in the working-storage
      *> section. X-BOTTOM, the item of its LINES AT BOTTOM phrase, is
      *> the record of X.
      *> Fails if only the size of the page body is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420acnf.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT X ASSIGN TO "m420acnx.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
<<         APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS W-LINES LINES LINES AT BOTTOM X-BOTTOM.
       01  F-REC PIC X(10).
       FD  X.
       01  X-BOTTOM PIC 99.
       WORKING-STORAGE SECTION.
       01  W-LINES PIC 99 VALUE 20.
       01  W-BOTTOM PIC 99 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
