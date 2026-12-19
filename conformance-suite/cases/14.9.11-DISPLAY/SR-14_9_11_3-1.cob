      *>--- conformance-case
      *> id: SR-14_9_11_3-1
      *> rules: [SR-14.9.11.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.11.3 SR1 (DISPLAY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPRULE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC X(5) VALUE "HELLO".
       01 WS-NUM PIC 9(3) VALUE 42.
       01 WS-PTR USAGE POINTER.
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           SET WS-PTR TO NULL
           IF WS-PTR = NULL
              DISPLAY "PTR NULL"
           END-IF
           DISPLAY WS-ALPHA
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-ALPHA WS-NUM-E
           STOP RUN.
