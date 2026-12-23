      *>--- conformance-case
      *> id: 2014-SR-14_9_41_2-1
      *> rules: [2014-SR-14.9.41.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.41.2 SR1 (SUPPRESS statement). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1581 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "supu.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT.
       E1-P.
      * violating line: a declarative, but not USE BEFORE REPORTING
           SUPPRESS PRINTING.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
