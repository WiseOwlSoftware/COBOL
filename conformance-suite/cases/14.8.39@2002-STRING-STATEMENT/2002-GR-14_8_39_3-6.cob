      *>--- conformance-case
      *> id: 2002-GR-14_8_39_3-6
      *> rules: [2002-GR-14.8.39.3-6, 1985-GR-VI.6.25.4-7,
      *>    2014-GR-14.9.39.3-6, GR-14.9.43.4-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2002:14.8.39.3 GR6 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DEST PIC X(10) VALUE ALL "*".
       01 WS-PTR  PIC 99 VALUE 3.
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABC" DELIMITED BY SIZE
               INTO WS-DEST WITH POINTER WS-PTR
               ON OVERFLOW DISPLAY "OVF1"
               NOT ON OVERFLOW DISPLAY "OK1"
           END-STRING
           DISPLAY WS-DEST
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           MOVE 9 TO WS-PTR
           STRING "XYZ" DELIMITED BY SIZE
               INTO WS-DEST WITH POINTER WS-PTR
               ON OVERFLOW DISPLAY "OVF2"
               NOT ON OVERFLOW DISPLAY "OK2"
           END-STRING
           DISPLAY WS-DEST
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           STOP RUN.
