      *>--- conformance-case
      *> id: 2014-SR-13_10_2-11
      *> rules: [2014-SR-13.10.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.10.2 SR11 (Constant entry). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1547 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RP.
       REPORT SECTION.
       RD RP.
       01 KG CONSTANT AS BYTE-LENGTH OF DL.
       01 DL TYPE DE LINE PLUS 1.
           03 EL COLUMN 1 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPF
           INITIATE RP
           GENERATE DL
           TERMINATE RP
           CLOSE RPF
           DISPLAY KG
           STOP RUN.
