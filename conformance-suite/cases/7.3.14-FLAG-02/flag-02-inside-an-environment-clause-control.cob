      *>--- conformance-case
      *> id: flag-02-inside-an-environment-clause-control
      *> rules: [2014-SR-7.3.11.2-1, SR-7.3.14.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of flag-02-inside-an-environment-clause: the
      *> directive stands between the ASSIGN and the ORGANIZATION
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7FLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "d3p7fl.dat"
<<     >>FLAG-02 ALL OFF
           ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
