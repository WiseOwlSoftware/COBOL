      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-6
      *> rules: [2002-SR-14.8.27.2-6, 2014-SR-14.9.27.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR6 (PERFORM statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2120 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 CNT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           SET IX TO 2.
           PERFORM VARYING CNT FROM IX BY 1.5 UNTIL CNT > 4
               CONTINUE
           END-PERFORM.
           DISPLAY CNT.
           STOP RUN.
