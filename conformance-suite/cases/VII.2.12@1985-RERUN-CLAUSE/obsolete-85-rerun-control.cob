      *>--- conformance-case
      *> id: obsolete-85-rerun-control
      *> rules: [1985-GR-VII.2.12-p1, 1985-GR-VII.2.10.1-p1,
      *>    1985-GR-VIII.2.6.1-p1, 1985-GR-IX.2.8.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-rerun: the program without the
      *> obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OBSF1".
           SELECT F2 ASSIGN TO "OBSF2".
       I-O-CONTROL.
<<         SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       FD  F2.
       01  F2-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
