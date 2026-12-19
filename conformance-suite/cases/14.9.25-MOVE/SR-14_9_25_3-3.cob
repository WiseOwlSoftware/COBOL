      *>--- conformance-case
      *> id: SR-14_9_25_3-3
      *> rules: [SR-14.9.25.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.25.3 SR3 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(5) VALUE SPACES.
       01 WS-C PIC 9(3) VALUE 0.
       01 WS-D PIC 9(3) VALUE 0.
       01  WS-C-E PIC ZZ9.
       01  WS-D-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "WORLD" TO WS-B
           DISPLAY WS-B
           MOVE WS-A TO WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           MOVE 42 TO WS-C
           MOVE WS-C TO WS-D
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           STOP RUN.
