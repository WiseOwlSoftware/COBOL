      *>--- conformance-case
      *> id: 2014-SR-14_9_44_2-6
      *> rules: [2014-SR-14.9.44.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.2 SR6 (UNSTRING statement). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1651 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.44.2 SR6. A refusal: identifier-7 is described PIC
      *> 99P, an integer item large enough whose picture uses the
      *> symbol P. Conforming control: 2014-SR-14_9_44_2-6-legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U6P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(6) VALUE "AB,CD5".
       01 R PIC X(6).
       01 P PIC 99P.
       PROCEDURE DIVISION.
           UNSTRING S INTO R WITH POINTER P.
           STOP RUN.
