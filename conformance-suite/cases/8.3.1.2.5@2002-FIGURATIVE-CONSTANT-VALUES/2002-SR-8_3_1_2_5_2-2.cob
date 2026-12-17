      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_5_2-2
      *> rules: [2002-SR-8.3.1.2.5.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.5.2 SR2 (Figurative constant values). A refusal:
      *> the rule forbids line 7 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL5506 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
           MOVE ALL 12 TO X.
           DISPLAY X.
           STOP RUN.
