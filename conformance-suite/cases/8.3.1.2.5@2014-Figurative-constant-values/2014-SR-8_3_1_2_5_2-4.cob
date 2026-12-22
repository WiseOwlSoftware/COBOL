      *>--- conformance-case
      *> id: 2014-SR-8_3_1_2_5_2-4
      *> rules: [2014-SR-8.3.1.2.5.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.2.5.2 SR4 (Figurative constant values). A refusal:
      *> the rule forbids line 12 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1670 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r6 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTSYM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS STAR IS 43.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X VALUE "a".
       PROCEDURE DIVISION.
           MOVE ALL Y TO X.
           DISPLAY X.
           STOP RUN.
