      *>--- conformance-case
      *> id: 2002-FMT-14_8_26_1
      *> rules: [2002-FMT-14.8.26.1, 2014-FMT-14.9.26.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.26.1 (OPEN statement). A refusal: the rule forbids
      *> line 13 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "OPENT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(5).
       PROCEDURE DIVISION.
           OPEN F
           CLOSE F
           STOP RUN.
