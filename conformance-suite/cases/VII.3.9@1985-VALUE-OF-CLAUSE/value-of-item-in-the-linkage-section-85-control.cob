      *>--- conformance-case
      *> id: value-of-item-in-the-linkage-section-85-control
      *> rules: [1985-SR-VII.3.9.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of value-of-item-in-the-linkage-section-85: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203VOLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m12vofl.dat".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 VALUE OF SUITE-LABEL-ITEM-2 IS W-ID.
       01  F1-REC PIC X(9).
       WORKING-STORAGE SECTION.
       01  W-ID PIC X(9) VALUE "FILE3".
       LINKAGE SECTION.
       01  L-ID PIC X(9).
       PROCEDURE DIVISION USING L-ID.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
