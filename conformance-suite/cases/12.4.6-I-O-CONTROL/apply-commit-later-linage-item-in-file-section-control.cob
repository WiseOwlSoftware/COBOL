      *>--- conformance-case
      *> id: apply-commit-later-linage-item-in-file-section-control
      *> rules: [SR-12.4.6.3.3-9]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3, A.4.11]
      *> source-format: fixed
      *>---
      *> The control of apply-commit-later-linage-item-in-file-section:
      *> the item of the LINES AT BOTTOM phrase is in working-storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACNK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420acnf.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT X ASSIGN TO "m420acnx.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS W-LINES LINES LINES AT BOTTOM W-BOTTOM.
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
