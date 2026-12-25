      *>--- conformance-case
      *> id: apply-commit-later-linage-item-based-control
      *> rules: [SR-12.4.6.3.3-10]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3, A.4.11]
      *> source-format: fixed
      *>---
      *> The control of apply-commit-later-linage-item-based:
      *> no item has a BASED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420acbf.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS W-LINES LINES LINES AT BOTTOM W-BOTTOM.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-LINES PIC 99 VALUE 20.
       01  W-BOTTOM PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
