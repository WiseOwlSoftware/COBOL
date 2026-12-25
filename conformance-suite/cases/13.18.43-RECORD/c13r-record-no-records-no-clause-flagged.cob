      *>--- conformance-case
      *> id: c13r-record-no-records-no-clause-flagged
      *> rules: [2002-SR-13.16.41.2-1, 2014-SR-13.18.43.2-1,
      *>     SR-13.18.43.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-record-clause-2002-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.3 SR1 "If no record description entries are
      *> specified in a file description entry for a file that is not a
      *> report file, the RECORD clause shall be specified."
      *> H has no record description entry and no RECORD clause, and it
      *> is no report file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRC01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT H ASSIGN TO "c13rrc3.dat".
       DATA DIVISION.
       FILE SECTION.
<<     FD  H.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
