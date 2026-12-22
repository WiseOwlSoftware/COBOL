      *>--- conformance-case
      *> id: 2014-SR-14_9_27_2-7
      *> rules: [2014-SR-14.9.27.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.27.2 SR7 (PERFORM statement). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2120 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *>--- conformance-case
      *> id: 2014-SR-14.9.27.2-7-after
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.27.2 SR7: zero in an AFTER phrase. Refused: COBOL2120 at the PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5578.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99.
       01 J PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 1
                   AFTER J FROM 1 BY 0 UNTIL J > 1
               CONTINUE
           END-PERFORM
           STOP RUN.
