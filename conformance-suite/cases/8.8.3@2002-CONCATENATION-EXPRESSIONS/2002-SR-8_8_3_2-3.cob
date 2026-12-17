      *>--- conformance-case
      *> id: 2002-SR-8_8_3_2-3
      *> rules: [2002-SR-8.8.3.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.3.2 SR3 (Concatenation expressions). A refusal: the
      *> rule forbids line 4 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1545 there; a compiler that accepts it
      *> fails. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BCAT.
       PROCEDURE DIVISION.
           DISPLAY BX"FFFFFFFFFFFFFFFFFFFF" & BX"FFFFFFFFFFFFFFFFFFFFF"
           STOP RUN.
