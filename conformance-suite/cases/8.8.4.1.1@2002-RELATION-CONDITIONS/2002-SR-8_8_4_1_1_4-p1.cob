      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1_4-p1
      *> rules: [2002-SR-8.8.4.1.1.4-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.4 p1 (Relation conditions). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2532 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) USAGE BINARY VALUE 123.
       01 D PIC 9(3) USAGE DISPLAY VALUE 123.
       01 A PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
           IF N = A
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
