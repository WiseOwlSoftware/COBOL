      *>--- conformance-case
      *> id: c13r-record-clause-2002-legal
      *> rules: [2002-SR-13.16.41.2-1, 2014-SR-13.18.43.2-1,
      *>     SR-13.18.43.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the RECORD clause syntax rules whose
      *> violations are the flagged tests c13r-record-*: each of those is
      *> this program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRCL2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT H ASSIGN TO "c13rrc3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  H RECORD CONTAINS 4 CHARACTERS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
