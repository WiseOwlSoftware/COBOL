      *>--- conformance-case
      *> id: 2002-SR-8_4_2_3_2-1
      *> rules: [2002-SR-8.4.2.3.2-1, 2014-SR-8.4.2.3.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.3.2 SR1 (Reference-modification). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1647 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC 9(4) USAGE BINARY VALUE 1234.
       01 WS-A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           DISPLAY WS-B(1:2).
           STOP RUN.
