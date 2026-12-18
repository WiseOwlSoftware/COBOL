      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-16
      *> rules: [2002-GR-14.8.10.3-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR16 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPNOEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG  PIC X VALUE SPACE.
       01 WS-CNT   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "HELLO"
               ON EXCEPTION
                   MOVE "E" TO WS-FLAG
               NOT ON EXCEPTION
                   MOVE "N" TO WS-FLAG
                   ADD 1 TO WS-CNT
           END-DISPLAY
           ADD 1 TO WS-CNT
           DISPLAY WS-FLAG
           DISPLAY WS-CNT
           STOP RUN.
