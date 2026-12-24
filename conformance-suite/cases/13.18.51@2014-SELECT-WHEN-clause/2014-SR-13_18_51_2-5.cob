      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-5
      *> rules: [2014-SR-13.18.51.2-5]
      *> accept: [2014]
      *> requires: [2014-A.3-21, 2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.51.2 SR5 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51S5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d51s5.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-PAD PIC X.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-PAD PIC X.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
