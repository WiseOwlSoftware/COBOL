      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p2
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 p2 (Simple conditions). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0869 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P1 TO NULL.
           IF P1 > NULL
               DISPLAY "POINTER REL"
           END-IF
           STOP RUN.
