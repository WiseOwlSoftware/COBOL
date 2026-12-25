      *>--- conformance-case
      *> id: merge-giving-record-larger-fixed-control
      *> rules: [2002-SR-14.8.23.2-12, 2014-SR-14.9.23.2-12,
      *>    SR-14.9.24.3-12, 1985-SR-XI.4.1.3-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-giving-record-larger-fixed:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGIV-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGIV.srt".
           SELECT F1 ASSIGN TO "MRGGIV1.dat".
           SELECT F2 ASSIGN TO "MRGGIV2.dat".
           SELECT FG ASSIGN TO "MRGGIVg.dat".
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
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
