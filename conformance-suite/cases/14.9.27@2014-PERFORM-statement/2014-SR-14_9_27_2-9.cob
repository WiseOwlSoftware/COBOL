      *>--- conformance-case
      *> id: 2014-SR-14_9_27_2-9
      *> rules: [2014-SR-14.9.27.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.27.2 SR9 (PERFORM statement). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2186 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR9N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "n.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-P1.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           PERFORM MAIN-P2 THRU D-P1.
           STOP RUN.
       MAIN-P2.
           CONTINUE.
