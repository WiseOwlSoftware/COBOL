      *>--- conformance-case
      *> id: merge-files-in-same-sort-merge-area-control
      *> rules: [1985-SR-XI.4.1.3-8, 2002-SR-14.8.23.2-11,
      *>    2014-SR-14.9.23.2-11, SR-14.9.24.3-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-files-in-same-sort-merge-area:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGSAM-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MGSAM.srt".
           SELECT SX ASSIGN TO "MGSAMx.srt".
           SELECT F1 ASSIGN TO "MGSAM1.dat".
           SELECT F2 ASSIGN TO "MGSAM2.dat".
           SELECT FG ASSIGN TO "MGSAMg.dat".
       I-O-CONTROL.
           SAME SORT-MERGE AREA FOR SX F1.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 99.
           05 SV PIC X(4).
       SD  SX.
       01  XR PIC X(6).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(5).
       FD  FG.
       01  RG PIC X(6).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
