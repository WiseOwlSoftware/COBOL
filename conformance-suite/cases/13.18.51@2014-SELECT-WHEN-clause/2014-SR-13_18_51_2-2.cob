      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-2
      *> rules: [2002-SR-13.16.49.2-2, 2014-SR-13.18.51.2-2,
      *>    SR-13.18.51.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_51_2-2-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2014:13.18.51.2 SR2 (SELECT WHEN clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7343 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51S2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d51s2.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
<<     01  F-A.
           05  F-A-KEY PIC X.
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
