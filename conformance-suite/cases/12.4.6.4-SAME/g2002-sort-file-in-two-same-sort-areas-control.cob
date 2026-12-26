      *>--- conformance-case
      *> id: g2002-sort-file-in-two-same-sort-areas-control
      *> rules: [SR-12.4.6.4.3-6, 2014-SR-12.4.6.2-6, 2002-SR-12.3.6.2-6,
      *>    FMT-12.4.6.4.2, 2014-SR-12.4.6.2-8, 2002-SR-12.3.6.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-sort-file-in-two-same-sort-areas:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESRTDBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SAMESRT1".
           SELECT F2 ASSIGN TO "SAMESRT2".
           SELECT S1 ASSIGN TO "SAMESRTS".
       I-O-CONTROL.
           SAME RECORD AREA F1 S1 SAME SORT AREA F2 S1.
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
