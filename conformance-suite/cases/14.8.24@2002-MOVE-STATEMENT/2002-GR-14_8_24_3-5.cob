      *>--- conformance-case
      *> id: 2002-GR-14_8_24_3-5
      *> rules: [GR-14.9.25.4-7, 2002-GR-14.8.24.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.25.4 GR7 is the same rule in 2023. ZERO takes the
      *> category of the numeric-edited and of the numeric receiver.
      *> Fails if ZERO is moved to either as a character, without
      *> editing.
      *> §2002:14.8.24.3 GR5 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGMOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED PIC ZZ9.99.
       01 WS-NUM PIC 9(3) VALUE 5.
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE ZERO TO WS-ED
           DISPLAY "[" WS-ED "]"
           MOVE ZERO TO WS-NUM
           ADD 1 TO WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           STOP RUN.
