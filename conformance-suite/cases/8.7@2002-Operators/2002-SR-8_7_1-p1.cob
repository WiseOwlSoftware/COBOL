      *>--- conformance-case
      *> id: 2002-SR-8_7_1-p1
      *> rules: [2002-SR-8.7.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.1 p1 (Operators). A refusal: the rule forbids line 9
      *> of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL2993 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 C PIC 99.
       PROCEDURE DIVISION.
           COMPUTE C = A+B
           DISPLAY C
           STOP RUN.
