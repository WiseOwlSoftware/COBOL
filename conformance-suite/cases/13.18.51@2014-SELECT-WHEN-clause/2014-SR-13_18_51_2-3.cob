      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-3
      *> rules: [2002-SR-13.16.49.2-3, 2014-SR-13.18.51.2-3,
      *>    SR-13.18.51.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_51_2-3-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2014:13.18.51.2 SR3 (SELECT WHEN clause). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7343 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51S3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d51s3.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
<<     01  F-B SELECT WHEN F-IS-A.
           05  F-B-KEY PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
