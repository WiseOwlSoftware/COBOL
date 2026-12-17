      *>--- conformance-case
      *> id: 2002-FMT-15_12_1
      *> rules: [2002-FMT-15.12.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.12.1 (BYTE-LENGTH function). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1504 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       01 WS-B PIC X(3) VALUE "XYZ".
       01 WS-N PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION BYTE-LENGTH (WS-A, WS-B)
           DISPLAY WS-N
           STOP RUN.
