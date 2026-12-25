      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-3-2-control
      *> rules: [2002-SR-12.3.6.2-3, 2014-SR-12.4.6.2-3, SR-12.4.6.4.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_6_2-3-2: no file is external.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESR3K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samesr3k-1.dat".
           SELECT F2 ASSIGN TO "samesr3k-2.dat".
           SELECT S1 ASSIGN TO "smxs.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR S1 F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
