      *>--- conformance-case
      *> id: 2002-SR-7_1_3_2-11
      *> rules: [2002-SR-7.1.3.2-11, 2014-SR-7.2.3.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR11 (REPLACE statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2697 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           REPLACE ==ZZZ
       >>SOURCE FORMAT IS FIXED
                   == BY ==X==.
           DISPLAY ZZZ.
           STOP RUN.
