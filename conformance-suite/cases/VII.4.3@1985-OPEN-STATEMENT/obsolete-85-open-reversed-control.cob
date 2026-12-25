      *>--- conformance-case
      *> id: obsolete-85-open-reversed-control
      *> rules: [1985-GR-VII.4.3.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-open-reversed: the program without
      *> the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OBSF1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         OPEN INPUT F1.
