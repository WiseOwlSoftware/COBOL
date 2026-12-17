      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-1
      *> rules: [2002-SR-A.2.6.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.2 SR1 (SEND statement). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL6170 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDCD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 IN-AREA PIC X(87).
       CD CD-OUT FOR OUTPUT.
       01 OUT-AREA PIC X(23).
       PROCEDURE DIVISION.
           SEND CD-IN FROM MSG WITH EMI.
           STOP RUN.
