      *>--- conformance-case
      *> id: 2002-SR-7_2_7_1-1
      *> rules: [2002-SR-7.2.7.1-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1 (Constant conditional expression). A refusal:
      *> the rule forbids line 4 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1619 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCE.
       PROCEDURE DIVISION.
       >>IF "A" < "B"
           DISPLAY "LT"
       >>END-IF
           DISPLAY "DONE"
           STOP RUN.
