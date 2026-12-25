      *>--- conformance-case
      *> id: pb485-level-77-file-section-ok
      *> rules: [2002-SR-13.16.31.2-2, 2014-SR-13.18.33.2-2, SR-13.18.33.3-2,
      *>    GR-8.5.1.3.2-2, 2014-FMT-13.2.1, 2014-FMT-13.4.1,
      *>    1985-SR-VI.5.7.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb485-level-77-file-section:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N3-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB485N3-C.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       01  F-BAD PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
