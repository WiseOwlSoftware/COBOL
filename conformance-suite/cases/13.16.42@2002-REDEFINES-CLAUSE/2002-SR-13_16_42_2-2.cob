      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-2
      *> rules: [2002-SR-13.16.42.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR2 (REDEFINES clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2739 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RDF01.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 77  X PIC X(4) VALUE "1234".
000600 01  Y REDEFINES X PIC 9(4).
000700 PROCEDURE DIVISION.
000800     DISPLAY X
000900     STOP RUN.
