      *>--- conformance-case
      *> id: FMT-15_16_2
      *> rules: [FMT-15.16.2, 2014-RV-15.6-T22.9, 2014-FMT-15.15.1,
      *>    RV-15.6-T21.10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.16.2 (CHAR-NATIONAL function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CHARNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE NAT-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1
           ALPHABET NAT-SEQUENCE FOR NATIONAL IS UCS-4.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-ORD PIC 999.
000600 01 WS-LEN PIC 9.
       01  WS-ORD-E PIC ZZ9.
       01  WS-LEN-E PIC X.
000700 PROCEDURE DIVISION.
000800     MOVE FUNCTION ORD(FUNCTION CHAR-NATIONAL(66)) TO WS-ORD
           MOVE WS-ORD TO WS-ORD-E
000900     DISPLAY WS-ORD-E
001000     MOVE FUNCTION LENGTH(FUNCTION CHAR-NATIONAL(66)) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
001100     DISPLAY WS-LEN-E
001200     STOP RUN.
