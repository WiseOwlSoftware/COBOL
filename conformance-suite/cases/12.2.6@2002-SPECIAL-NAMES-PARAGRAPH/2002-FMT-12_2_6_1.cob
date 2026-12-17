      *>--- conformance-case
      *> id: 2002-FMT-12_2_6_1
      *> rules: [2002-FMT-12.2.6.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.1 (SPECIAL-NAMES paragraph). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0305 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEX-LETTER IS "A" THROUGH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           IF W1 IS HEX-LETTER
               DISPLAY "YES"
           ELSE
               DISPLAY "NO"
           END-IF
           STOP RUN.
