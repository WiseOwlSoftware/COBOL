      *>--- conformance-case
      *> id: g85-same-area-partly-in-same-sort-area-control
      *> rules: [1985-SR-XI.2.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of g85-same-area-partly-in-same-sort-area:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESRTCBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SAMESRT1".
           SELECT F2 ASSIGN TO "SAMESRT2".
           SELECT S1 ASSIGN TO "SAMESRTS".
       I-O-CONTROL.
           SAME AREA F1 F2 SAME SORT AREA F1 F2 S1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       SD  S1.
       01  S1-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
