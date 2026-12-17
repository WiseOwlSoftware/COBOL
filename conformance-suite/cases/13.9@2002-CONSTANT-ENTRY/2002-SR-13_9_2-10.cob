      *>--- conformance-case
      *> id: 2002-SR-13_9_2-10
      *> rules: [2002-SR-13.9.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR10 (Constant entry). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(5).
       LINKAGE SECTION.
       01 P1 PIC X ANY LENGTH.
       01 R1 PIC 9(4).
       01 C1 CONSTANT AS LENGTH OF P1.
       PROCEDURE DIVISION USING P1 RETURNING R1.
           MOVE C1 TO R1.
           GOBACK.
       END FUNCTION FLEN.
