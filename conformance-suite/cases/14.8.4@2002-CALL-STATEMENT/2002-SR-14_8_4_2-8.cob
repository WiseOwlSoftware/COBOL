      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-8
      *> rules: [2002-SR-14.8.4.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR8 (CALL statement). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1683 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.4.2 SR8: a bit identifier-3 shall be referenced only
      *> with fixed-point numeric literals in its subscripts and
      *> reference modifiers, and be aligned on a byte boundary.
      *> B1(1:N) uses the data item N as its length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR8R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 8.
       01 BG.
          05 B1 PIC 1(16) USAGE BIT VALUE B"0000000000000000".
       PROCEDURE DIVISION.
           CALL "SR8S" RETURNING B1(1:N)
           DISPLAY B1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR8S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING LR.
           MOVE B"10100101" TO LR
           GOBACK.
       END PROGRAM SR8S.
       END PROGRAM SR8R.
