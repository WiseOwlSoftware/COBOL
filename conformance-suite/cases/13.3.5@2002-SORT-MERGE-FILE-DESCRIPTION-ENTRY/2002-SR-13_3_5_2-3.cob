      *>--- conformance-case
      *> id: 2002-SR-13_3_5_2-3
      *> rules: [2002-SR-13.3.5.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.5.2 SR3 (Sort-merge file description entry). A
      *> refusal: the rule forbids line 12 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL1692 there; a compiler
      *> that accepts it fails. Placed from the audit's draft, confirmed
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT SORT-FILE.
           STOP RUN.
