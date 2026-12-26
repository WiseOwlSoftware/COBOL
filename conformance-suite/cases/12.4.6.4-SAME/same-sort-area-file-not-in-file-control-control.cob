      *>--- conformance-case
      *> id: same-sort-area-file-not-in-file-control-control
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2,
      *>    2002-SR-12.3.6.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of same-sort-area-file-not-in-file-control:
      *> the clause names F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMSNFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samsnf1.dat".
           SELECT S1 ASSIGN TO "samsnfs.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR S1 F1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
