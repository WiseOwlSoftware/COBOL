      *>--- conformance-case
      *> id: merge-key-holding-occurs-depending-control
      *> rules: [1985-SR-XI.4.1.3-4, 2002-SR-14.8.23.2-4,
      *>    2014-SR-14.9.23.2-4, SR-14.9.24.3-4]
      *> source-format: fixed
      *> accept: {from: 85}
      *>---
      *> The control of
      *> merge-key-holding-occurs-depending:
      *> the key is the same group item, whose table has a fixed
      *> number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKODO-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET S1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGKODO.srt".
           SELECT F1 ASSIGN TO "MRGKODO1.dat".
           SELECT F2 ASSIGN TO "MRGKODO2.dat".
           SELECT FG ASSIGN TO "MRGKODOg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD CONTAINS 8 CHARACTERS.
       01  SR.
           05 SV PIC X(6).
           05 GK.
              10 T PIC 9 OCCURS 2 TIMES.
       FD  F1.
       01  R1 PIC X(8).
       FD  F2.
       01  R2 PIC X(8).
       FD  FG.
       01  RG PIC X(8).
       WORKING-STORAGE SECTION.
       01 WK PIC 9.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY GK
           COLLATING SEQUENCE IS S1
           USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
