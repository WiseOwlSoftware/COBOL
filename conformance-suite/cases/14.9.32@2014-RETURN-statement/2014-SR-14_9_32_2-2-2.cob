      *>--- conformance-case
      *> id: 2014-SR-14_9_32_2-2-2
      *> rules: [2014-SR-14.9.32.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.32.2 SR2 (RETURN statement). A refusal: the rule
      *> forbids line 26 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1994 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RT2NUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "rt2n.srt".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 R1 PIC X(4).
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 WN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT S1 ON ASCENDING KEY R1
               INPUT PROCEDURE IN1 OUTPUT PROCEDURE OUT1
           STOP RUN.
       IN1 SECTION.
       I1.
           MOVE "0042" TO R1
           RELEASE R1.
       OUT1 SECTION.
       O1.
           RETURN S1 INTO WN AT END CONTINUE END-RETURN.
