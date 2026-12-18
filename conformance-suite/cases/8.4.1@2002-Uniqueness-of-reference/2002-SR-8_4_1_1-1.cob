      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-1
      *> rules: [2002-SR-8.4.1.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 SR1 (Uniqueness of reference). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIQREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP-1.
           05  ITEM-A   PIC X(3) VALUE "ONE".
       01  GRP-2.
           05  ITEM-AA  PIC X(3) VALUE "TWO".
       01  ITEMA        PIC X(5) VALUE "THREE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ITEM-A
           DISPLAY ITEM-AA
           DISPLAY ITEMA
           STOP RUN.
