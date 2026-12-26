      *>--- conformance-case
      *> id: flag-02-inside-an-environment-clause
      *> rules: [2014-SR-7.3.11.2-1, SR-7.3.14.3-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: flag-02-inside-an-environment-clause-control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.3 SR1 (§2014:7.3.11.2 SR1): "The FLAG-02
      *> directive may be specified only between clauses in divisions
      *> other than the procedure division and only between statements
      *> in the procedure division." The marked one stands in the
      *> environment division, inside the ORGANIZATION clause of a file
      *> control entry. Fails if only data description entries and
      *> statements are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7FL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "d3p7fl.dat"
           ORGANIZATION IS
<<     >>FLAG-02 ALL OFF
           SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
