      *>--- conformance-case
      *> id: 2014-SR-14_9_2_2-3
      *> rules: [2014-SR-14.9.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.2.2 SR3 (ADD statement). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0844 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDS3.
      *> Refused (COBOL0844): literal-2 is an alphanumeric literal.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "123".
       01 N PIC 9(3) VALUE 7.
       01 R PIC 9(4).
       01 E PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO "5" GIVING R.
           STOP RUN.
