      *>--- conformance-case
      *> id: same-area-external-file-85-control
      *> rules: [1985-SR-VII.2.13.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of same-area-external-file-85: neither file of the
      *> clause is external.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEXTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samext1.dat".
           SELECT F2 ASSIGN TO "samext2.dat".
           SELECT F3 ASSIGN TO "samext3.dat".
       I-O-CONTROL.
           SAME AREA FOR F3 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  F3.
       01  F3-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
