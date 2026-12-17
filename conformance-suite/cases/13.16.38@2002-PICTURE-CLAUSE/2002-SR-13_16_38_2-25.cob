      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-25
      *> rules: [2002-SR-13.16.38.2-25]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR25 (PICTURE clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0808 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOATC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "L"
           CURRENCY SIGN IS "JPY" WITH PICTURE SYMBOL "Y".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC LLYY9.
       PROCEDURE DIVISION.
           MOVE 12 TO X.
           STOP RUN.
