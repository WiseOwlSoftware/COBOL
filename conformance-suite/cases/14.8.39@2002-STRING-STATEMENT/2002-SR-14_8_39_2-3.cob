      *>--- conformance-case
      *> id: 2002-SR-14_8_39_2-3
      *> rules: [2002-SR-14.8.39.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.2 SR3 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(5) VALUE "WORLD".
       01 WS-OUT PIC X(12) VALUE ALL "*".
       01 WS-PTR PIC 99 VALUE 1.
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
           STRING WS-A DELIMITED BY SIZE
                  " " DELIMITED BY SIZE
                  WS-B DELIMITED BY SIZE
                  INTO WS-OUT WITH POINTER WS-PTR
           END-STRING
           DISPLAY WS-OUT
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           STOP RUN.
