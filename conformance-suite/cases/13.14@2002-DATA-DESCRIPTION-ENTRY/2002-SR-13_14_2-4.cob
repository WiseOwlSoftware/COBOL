      *>--- conformance-case
      *> id: 2002-SR-13_14_2-4
      *> rules: [2002-SR-13.14.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR4 (Data description entry). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2739 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 B PIC X(4) REDEFINES A.
       PROCEDURE DIVISION.
           DISPLAY B.
           STOP RUN.
