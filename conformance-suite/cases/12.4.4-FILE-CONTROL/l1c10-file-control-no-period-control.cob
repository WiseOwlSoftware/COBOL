      *>--- conformance-case
      *> id: l1c10-file-control-no-period-control
      *> rules: [FMT-12.4.4.2, 2014-FMT-12.4.3.1, 2002-FMT-12.3.3.1,
      *>    1985-SR-III.2-p213]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of l1c10-file-control-no-period: the paragraph
      *> header FILE-CONTROL has its separator period, and the first
      *> entry begins on the same line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C10N2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL. SELECT L1C10G1 ASSIGN TO "L1C10N2C.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD L1C10G1.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
