      *>--- conformance-case
      *> id: 2014-SR-10_6_2-2
      *> rules: [2014-SR-10.6.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.6.2 SR2 (COBOL compilation group). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1513 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G162P AS "G162X" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END PROGRAM G162P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G162D AS "G162X".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC X(4).
       PROCEDURE DIVISION USING L-N.
           GOBACK.
       END PROGRAM G162D.
