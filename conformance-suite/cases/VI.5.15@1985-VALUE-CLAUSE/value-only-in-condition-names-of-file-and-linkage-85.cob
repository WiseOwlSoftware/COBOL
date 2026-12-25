      *>--- conformance-case
      *> id: value-only-in-condition-names-of-file-and-linkage-85
      *> rules: [1985-GR-VI.5.15.6-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of value-below-level-01-in-the-file-section-85 and
      *> value-below-level-01-in-the-linkage-section-85: in both
      *> sections only condition-name entries have a VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006FL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1006f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  R1 PIC X.
           05  R2 PIC X.
               88  R2-B VALUE "B".
       LINKAGE SECTION.
       01  L.
           05  L1 PIC X.
           05  L2 PIC X.
               88  L2-B VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
