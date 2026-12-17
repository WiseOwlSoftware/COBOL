      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_1_3_1
      *> rules: [2002-FMT-8.8.4.1.3.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.3.1 (Class condition). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL3318 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
           IF "123" IS NUMERIC
               DISPLAY "NUM OK"
           END-IF
           STOP RUN.
