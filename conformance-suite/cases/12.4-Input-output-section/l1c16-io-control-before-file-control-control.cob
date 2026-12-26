      *>--- conformance-case
      *> id: l1c16-io-control-before-file-control-control
      *> rules: [FMT-12.4.2, 2014-FMT-12.4.1, 2002-FMT-12.3.1,
      *>    1985-FMT-IV.6.2.3.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of l1c16-io-control-before-file-control: the same
      *> two paragraphs in the order in which §2023:12.4.2 and
      *> §1985:IV.6.2.3.1 print them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C16NC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F2 ASSIGN TO "L1C16N2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "L1C16N3.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR F2 F3.
       DATA DIVISION.
       FILE SECTION.
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       PROCEDURE DIVISION.
       N-MAIN.
           DISPLAY "DONE".
           STOP RUN.
