      *>--- conformance-case
      *> id: 2014-SR-14_9_27_2-2-3
      *> rules: [2014-SR-14.9.27.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.27.2 SR2 (PERFORM statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPfrom.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GA PIC 9 VALUE 2.
       01 I PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM G BY 1 UNTIL I > 3
               CONTINUE
           END-PERFORM
           STOP RUN.
