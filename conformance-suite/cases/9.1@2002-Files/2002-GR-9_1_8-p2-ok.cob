      *>--- conformance-case
      *> id: 2002-GR-9_1_8-p2-ok
      *> rules: [2002-GR-9.1.8-p2, 2014-GR-9.1.8-p2, GR-9.1.8.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-9_1_8-p2: the same program with
      *> sequential access. It translates and prints DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQACC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "seqdata.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
