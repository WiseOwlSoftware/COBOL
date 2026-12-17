      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1_2-2
      *> rules: [2002-SR-8.8.4.1.1.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.2 SR2 (Relation conditions). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL0869 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RELTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 PTR USAGE POINTER.
000600 01 NUM PIC 9 VALUE 0.
000700 PROCEDURE DIVISION.
000800     IF PTR = NUM
000900         DISPLAY "EQUAL"
001000     END-IF
001100     STOP RUN.
