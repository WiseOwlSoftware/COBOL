      *>--- conformance-case
      *> id: same-area-third-file-external-85-control
      *> rules: [1985-SR-VII.2.13.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of same-area-third-file-external-85: the external
      *> file F3 is not named in the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEX3K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samex31.dat".
           SELECT F2 ASSIGN TO "samex32.dat".
           SELECT F3 ASSIGN TO "samex33.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  F3 IS EXTERNAL.
       01  F3-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
