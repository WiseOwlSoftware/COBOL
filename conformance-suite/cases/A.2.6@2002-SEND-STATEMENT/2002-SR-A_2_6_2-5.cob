      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-5
      *> rules: [2002-SR-A.2.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.2 SR5 (SEND statement). A refusal: the rule forbids
      *> line 16 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1639 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT.
       PROCEDURE DIVISION.
           MOVE 5 TO OUT-LEN
           SEND OUT-CD FROM MSG WITH EMI AFTER ADVANCING MY-ALPHA
           STOP RUN.
