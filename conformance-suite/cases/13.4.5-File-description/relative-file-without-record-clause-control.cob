      *>--- conformance-case
      *> id: relative-file-without-record-clause-control
      *> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3,
      *>    SR-13.4.5.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of relative-file-without-record-clause: the file
      *> description entry has a RECORD clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310RFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m1310rf.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 10 CHARACTERS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
