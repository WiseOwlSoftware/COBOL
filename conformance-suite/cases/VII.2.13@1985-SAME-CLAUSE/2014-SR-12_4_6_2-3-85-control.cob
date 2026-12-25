      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-3-85-control
      *> rules: [1985-SR-VII.2.13.3-2, 1985-SR-XI.2.5.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_6_2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESR3BK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s3x1.dat".
           SELECT F2 ASSIGN TO "s3x2.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F2.
       01 F2-REC PIC X(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
