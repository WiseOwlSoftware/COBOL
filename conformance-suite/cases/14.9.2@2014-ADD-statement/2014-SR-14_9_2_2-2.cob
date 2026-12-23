      *>--- conformance-case
      *> id: 2014-SR-14_9_2_2-2
      *> rules: [2014-SR-14.9.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.2.2 SR2 (ADD statement). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0844 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDS2.
      *> Refused (COBOL0844): identifier-2 of format 2 is alphanumeric.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "123".
       01 N PIC 9(3) VALUE 7.
       01 R PIC 9(4).
       01 E PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO X GIVING R.
           STOP RUN.
