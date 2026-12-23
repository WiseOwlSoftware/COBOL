      *>--- conformance-case
      *> id: 2002-GR-8_5_3-1-2
      *> rules: [2002-GR-8.5.3-1, 2014-GR-8.5.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 GR1 (Data description and representation). A
      *> refusal: the rule forbids line 29 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL1688 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSUB IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01 MONEY-T TYPEDEF STRONG.
          05 M-AMT PIC U999.
       01 P TYPE MONEY-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM CURSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURMATCH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       REPOSITORY.
           PROGRAM CURSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MONEY-T TYPEDEF STRONG.
          05 M-AMT PIC U999.
       01 W TYPE MONEY-T.
       PROCEDURE DIVISION.
           MOVE 7 TO M-AMT OF W
           CALL CURSUB USING W
           DISPLAY "[" M-AMT OF W "]"
           STOP RUN.
       END PROGRAM CURMATCH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MONEY-T TYPEDEF STRONG.
          05 M-AMT PIC U999.
       LINKAGE SECTION.
       01 P TYPE MONEY-T.
       PROCEDURE DIVISION USING P.
           MOVE 42 TO M-AMT OF P
           GOBACK.
       END PROGRAM CURSUB.
