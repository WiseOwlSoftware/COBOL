      *>--- conformance-case
      *> id: 2002-SR-13_14_2-7
      *> rules: [2002-SR-13.14.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR7 (Data description entry). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2404 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER GLOBAL PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY WS-B.
           STOP RUN.
