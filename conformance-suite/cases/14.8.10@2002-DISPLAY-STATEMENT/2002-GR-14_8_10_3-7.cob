      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-7
      *> rules: [2002-GR-14.8.10.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR7 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPNOUPON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9(3) VALUE 42.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY "NO UPON PHRASE"
           MOVE WS-N TO WS-N-E
           DISPLAY WS-A " " WS-N-E
           STOP RUN.
