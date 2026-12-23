      *>--- conformance-case
      *> id: 2002-GR-14-p3
      *> rules: [2002-GR-14-p3, 2014-GR-14.1-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14 p3 (Procedure division). A refusal: the rule forbids
      *> line 4 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 INTERFACE-ID. IFACE1.
000300 PROCEDURE DIVISION.
000400     DISPLAY "X".
000500 IDENTIFICATION DIVISION.
000600 METHOD-ID. M1.
000700 PROCEDURE DIVISION.
000800 END METHOD M1.
000900 END INTERFACE IFACE1.
