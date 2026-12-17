      *>--- conformance-case
      *> id: 2002-SR-14_8_5_2-2
      *> rules: [2002-SR-14.8.5.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.2 SR2 (CANCEL statement). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL7736 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CANCEL 1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
