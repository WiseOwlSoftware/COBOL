      *>--- conformance-case
      *> id: 2002-SR-14_8_40_2-1-2
      *> rules: [2002-SR-14.8.40.2-1, 2014-SR-14.7.6-2,
      *>    2014-GR-14.9.40.3-6, 2014-SR-14.9.40.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.2 SR1 (SUBTRACT statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0805 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(20) VALUE 1.
       01 B PIC SV9(12) VALUE 0.5.
       01 C PIC S9(19) VALUE 1.
       PROCEDURE DIVISION.
           SUBTRACT A FROM B.
           STOP RUN.
