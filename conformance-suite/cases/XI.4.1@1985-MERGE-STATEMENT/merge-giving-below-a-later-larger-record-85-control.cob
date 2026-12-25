      *>--- conformance-case
      *> id: merge-giving-below-a-later-larger-record-85-control
      *> rules: [1985-SR-XI.4.1.3-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of merge-giving-below-a-later-larger-record-85: the
      *> GIVING file has records of 8 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21GC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "M21GC.TMP".
           SELECT F1 ASSIGN TO "M21GC1.DAT".
           SELECT F2 ASSIGN TO "M21GC2.DAT".
           SELECT FG ASSIGN TO "M21GCG.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR-A.
           05  SK PIC 99.
           05  SV PIC X(2).
       01  SR-B PIC X(8).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       FD  FG
           RECORD CONTAINS 8 CHARACTERS.
       01  RG PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
