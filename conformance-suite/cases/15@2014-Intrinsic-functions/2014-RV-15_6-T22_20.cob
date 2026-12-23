      *>--- conformance-case
      *> id: 2014-RV-15_6-T22_20
      *> rules: [2014-RV-15.6-T22.20, 2014-FMT-15.26.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 20 (Intrinsic functions). A refusal:
      *> the rule forbids line 17 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL0900 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r34 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "f1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X.
       WORKING-STORAGE SECTION.
       01 X PIC X(12).
       01 XN PIC N(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION EXCEPTION-FILE-N (F1) TO XN
           STOP RUN.
