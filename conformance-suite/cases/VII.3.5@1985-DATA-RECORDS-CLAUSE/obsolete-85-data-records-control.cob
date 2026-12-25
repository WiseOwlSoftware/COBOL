      *>--- conformance-case
      *> id: obsolete-85-data-records-control
      *> rules: [1985-GR-VII.3.5.1-p1, 1985-GR-VIII.3.2.4-3,
      *>    1985-GR-IX.3.2.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-data-records: the program without
      *> the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OBSF1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
<<         RECORD CONTAINS 4 CHARACTERS.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
