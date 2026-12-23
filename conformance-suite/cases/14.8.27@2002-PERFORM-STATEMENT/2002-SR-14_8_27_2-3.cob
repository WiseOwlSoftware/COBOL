      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-3
      *> rules: [2002-SR-14.8.27.2-3, 2014-SR-14.9.27.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR3 (PERFORM statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY "1" UNTIL I > 3
               DISPLAY I
           END-PERFORM
           STOP RUN.
