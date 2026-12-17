      *>--- conformance-case
      *> id: 2002-GR-8_5_3-1
      *> rules: [2002-GR-8.5.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 GR1 (Data description and representation). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL0808 there; a compiler
      *> that accepts it fails. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURMAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "W"
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "Q".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC WWQ9.
       PROCEDURE DIVISION.
           MOVE 12 TO E1
           DISPLAY E1
           STOP RUN.
