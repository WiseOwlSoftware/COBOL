      *>--- conformance-case
      *> id: GR-14_9_31_4-2
      *> rules: [GR-14.9.31.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.31.4 GR2 (RECEIVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG    PIC X(4) VALUE "XXXX".
       01  WS-FLAG   PIC X(3) VALUE "NON".
       PROCEDURE DIVISION.
       MAIN-PARA.
           RECEIVE WS-MSG
               CONTINUE AFTER 0 SECONDS
               ON EXCEPTION
                   MOVE "EXC" TO WS-FLAG
               NOT ON EXCEPTION
                   MOVE "OK " TO WS-FLAG
           END-RECEIVE
           DISPLAY WS-FLAG
           DISPLAY "[" WS-MSG "]"
           STOP RUN.
