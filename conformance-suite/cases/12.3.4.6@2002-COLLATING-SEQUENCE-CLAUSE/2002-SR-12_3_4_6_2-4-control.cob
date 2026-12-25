      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-4-control
      *> rules: [2002-SR-12.3.4.6.2-4, 2014-SR-12.4.4.6.2-4,
      *>    SR-12.4.5.7.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_3_4_6_2-4:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4NEGK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "SR4NEGK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               COLLATING SEQUENCE OF IDX-KEY IS STD.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05  IDX-KEY  PIC X.
           05  IDX-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
