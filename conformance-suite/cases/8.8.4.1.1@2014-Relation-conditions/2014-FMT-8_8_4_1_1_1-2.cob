      *>--- conformance-case
      *> id: 2014-FMT-8_8_4_1_1_1-2
      *> rules: [2014-FMT-8.8.4.1.1.1, 2014-GR-8.8.4.1.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.1 (Relation conditions). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5995 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       01 X4 PIC X(4) VALUE "AB".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 BA PIC 1(4) VALUE B"1010".
       01 BB PIC 1(4) VALUE B"0101".
       PROCEDURE DIVISION.
       P-1.
           IF BA > BB DISPLAY "X".
           STOP RUN.
