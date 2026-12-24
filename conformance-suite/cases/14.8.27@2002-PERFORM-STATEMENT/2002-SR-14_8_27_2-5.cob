      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-5
      *> rules: [2002-SR-14.8.27.2-5, 2014-SR-14.9.27.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR5 (PERFORM statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2120 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
           PERFORM VARYING IX FROM 0 BY 1 UNTIL IX = 3
               CONTINUE
           END-PERFORM
           STOP RUN.
