      *>--- conformance-case
      *> id: 2002-SR-13_13_2-1
      *> rules: [2002-SR-13.13.2-1, 2014-SR-13.15.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR1 (Report group description entry). A refusal:
      *> the rule forbids line 5 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL5506 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 TYPE IS DETAIL.
           05 F1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY F1.
           STOP RUN.
