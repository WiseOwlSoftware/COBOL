      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-1
      *> rules: [2002-SR-14.8.33.2-1]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-14_8_33_2-1-control
      *>---
      *> §2002:14.8.33.2 SR1 (REWRITE statement). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
           OPEN I-O F1
           READ F1
<<         REWRITE F1-REC FROM F1-REC
           CLOSE F1
           STOP RUN.
