      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-9
      *> rules: [2002-SR-13.16.58.2-9, 2014-SR-14.9.24.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR9 (USAGE clause). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0809 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-ENTRY PIC X OCCURS 5 TIMES INDEXED BY TX.
       01 WS-IDX USAGE INDEX.
       01 WS-NUM PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           SET TX TO 3.
           SET WS-IDX TO TX.
           MOVE WS-IDX TO WS-NUM.
           DISPLAY "DONE".
           STOP RUN.
