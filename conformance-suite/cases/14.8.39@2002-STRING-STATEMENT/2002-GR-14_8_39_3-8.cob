      *>--- conformance-case
      *> id: 2002-GR-14_8_39_3-8
      *> rules: [2002-GR-14.8.39.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.3 GR8 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STROVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DEST PIC X(5) VALUE "XXXXX".
       01 WS-PTR PIC 99 VALUE 1.
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
           STRING "ABCDEFG" DELIMITED BY SIZE
               INTO WS-DEST WITH POINTER WS-PTR
               ON OVERFLOW DISPLAY "OVERFLOW 1"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW 1"
           END-STRING
           DISPLAY WS-DEST
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           MOVE "XXXXX" TO WS-DEST
           MOVE 0 TO WS-PTR
           STRING "AB" DELIMITED BY SIZE
               INTO WS-DEST WITH POINTER WS-PTR
               ON OVERFLOW DISPLAY "OVERFLOW 2"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW 2"
           END-STRING
           DISPLAY WS-DEST
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           STOP RUN.
