      *>--- conformance-case
      *> id: suite02-rerun-control
      *> rules: [FMT-12.4.6.4.2, 2014-FMT-12.4.5.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-rerun-flagged: the program with a SAME
      *> AREA clause in the I-O-CONTROL paragraph where the RERUN
      *> clause stood. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2RRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO FILE1.
           SELECT F2 ASSIGN TO FILE2.
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(8).
       FD  F2.
       01  R2 PIC X(8).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
