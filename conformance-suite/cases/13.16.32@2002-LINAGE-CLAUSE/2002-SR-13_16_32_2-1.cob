      *>--- conformance-case
      *> id: 2002-SR-13_16_32_2-1
      *> rules: [2002-SR-13.16.32.2-1, 2014-SR-13.18.34.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.32.2 SR1 (LINAGE clause). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2025 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS PAGE-LINES LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  PAGE-LINES PIC S9(3) VALUE 60.
       01  PAGE-LINES-U PIC 9(3) VALUE 60.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT-FILE
           CLOSE PRT-FILE
           DISPLAY "OK"
           STOP RUN.
