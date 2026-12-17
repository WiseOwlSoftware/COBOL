      *>--- conformance-case
      *> id: 2002-SR-7_2_7_1-2
      *> rules: [2002-SR-7.2.7.1-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR2 (Constant conditional expression). A refusal:
      *> the rule forbids line 4 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1619 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CTARITH.
000300 PROCEDURE DIVISION.
000400 >>IF 4 / 0 = 2
000500     DISPLAY "TRUE"
000600 >>ELSE
000700     DISPLAY "FALSE"
000800 >>END-IF
000900     STOP RUN.
