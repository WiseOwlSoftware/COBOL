      *>--- conformance-case
      *> id: merge-giving-report-file-control
      *> rules: [2002-SR-14.8.23.2-9, 2014-SR-14.9.23.2-9,
      *>    SR-14.9.24.3-9, 1985-SR-XIII.3.2.3-5]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-giving-report-file:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGRPT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGRPT.srt".
           SELECT F1 ASSIGN TO "MRGRPT1.dat".
           SELECT F2 ASSIGN TO "MRGRPT2.dat".
           SELECT FG ASSIGN TO "MRGRPTg.dat".
           SELECT FR ASSIGN TO "MRGRPT.rpt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01 SR.
          05 SK PIC 99.
          05 SV PIC X(4).
       FD  F1.
       01 R1 PIC X(6).
       FD  F2.
       01 R2 PIC X(6).
       FD  FG.
       01 RG PIC X(6).
       FD  FR REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
