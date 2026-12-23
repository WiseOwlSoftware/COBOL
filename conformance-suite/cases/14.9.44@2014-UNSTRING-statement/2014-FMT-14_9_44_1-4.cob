      *>--- conformance-case
      *> id: 2014-FMT-14_9_44_1-4
      *> rules: [2014-FMT-14.9.44.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.1 (UNSTRING statement). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2269 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSOVT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(8) VALUE "AB,CDE,F".
       01 R1 PIC X(4).
       01 R2 PIC X(4).
       01 D1 PIC X.
       01 D2 PIC X.
       01 C1 PIC 9.
       01 C2 PIC 9.
       01 P PIC 99 VALUE 1.
       01 T PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING S DELIMITED BY "," INTO R1
               ON OVERFLOW DISPLAY "A"
               ON OVERFLOW DISPLAY "B"
           END-UNSTRING.
           STOP RUN.
