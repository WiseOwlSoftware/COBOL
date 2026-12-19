      *>--- conformance-case
      *> id: 2002-SR-13_14_2-7-legal
      *> rules: [2002-SR-13.14.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR7 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SHARED PIC X(5) GLOBAL VALUE "HELLO".
       01 WS-EXT PIC 9(3) EXTERNAL.
       01  WS-EXT-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 42 TO WS-EXT
           CALL "INNERP"
           DISPLAY WS-SHARED
           MOVE WS-EXT TO WS-EXT-E
           DISPLAY WS-EXT-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY WS-SHARED
           MOVE "WORLD" TO WS-SHARED
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
