      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-30
      *> rules: [2002-SR-13.16.38.2-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR30 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1935 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.$9.
       PROCEDURE DIVISION.
           MOVE 1.5 TO X
           DISPLAY X
           STOP RUN.
