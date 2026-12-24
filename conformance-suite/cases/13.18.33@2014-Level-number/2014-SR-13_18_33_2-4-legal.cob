      *>--- conformance-case
      *> id: 2014-SR-13_18_33_2-4-legal
      *> rules: [2014-SR-13.18.33.2-4]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.33.2 SR4 (Level-number). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L4RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "l4r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DE1 TYPE DE LINE PLUS 1.
           49  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED"
           STOP RUN.
