      *>--- conformance-case
      *> id: 2002-SR-8_8_4_2_4_2-3
      *> rules: [2002-SR-8.8.4.2.4.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.4.2 SR3 (Abbreviated combined relation
      *> conditions). A refusal: the rule forbids line 7 of the program
      *> below, and WiseOwl refuses it at 2002 with COBOL0902 there; a
      *> compiler that accepts it fails. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNOTNOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           IF A = 1 OR NOT NOT = 2
               DISPLAY "Y"
           END-IF
           STOP RUN.
