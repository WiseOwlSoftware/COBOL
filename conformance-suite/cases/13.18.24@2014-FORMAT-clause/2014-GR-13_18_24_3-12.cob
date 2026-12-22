      *>--- conformance-case
      *> id: 2014-GR-13_18_24_3-12
      *> rules: [2014-GR-13.18.24.3-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.24.3 GR12 (FORMAT clause). A refusal: the rule
      *> forbids line 29 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL6847 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: the two FORMAT clauses differ in their phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D12A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d12.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL
           RECORD VARYING FROM 1 TO 40 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           CALL "D12B"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D12B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d12.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL
           RECORD VARYING FROM 1 TO 40 CHARACTERS
           FORMAT CHARACTER NUMERIC DATA.
       01  F-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           EXIT PROGRAM.
       END PROGRAM D12B.
       END PROGRAM D12A.
