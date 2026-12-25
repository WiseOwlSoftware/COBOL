      *>--- conformance-case
      *> id: GR-14_9_43_4-4
      *> rules: [GR-14.9.43.4-4, 2014-GR-14.9.39.3-4, GR-14.9.43.4-8,
      *>    GR-14.9.43.4-6, 2014-GR-14.9.39.3-6, 2002-GR-14.8.39.3-6,
      *>    1985-GR-VI.6.25.4-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.4 GR4 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.43.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-PTR PIC 99 VALUE 1.
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "XY" DELIMITED BY SIZE
               INTO WS-OUT WITH POINTER WS-PTR
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-STRING
           DISPLAY WS-OUT
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           MOVE 0 TO WS-PTR
           STRING "PQ" DELIMITED BY SIZE
               INTO WS-OUT WITH POINTER WS-PTR
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-STRING
           DISPLAY WS-OUT
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           STOP RUN.
