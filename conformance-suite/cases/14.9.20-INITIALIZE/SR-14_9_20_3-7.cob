      *>--- conformance-case
      *> id: SR-14_9_20_3-7
      *> rules: [SR-14.9.20.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.20.3 SR7 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITRCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-N PIC 9(3) VALUE 123.
       01 WS-SRC PIC X(3) VALUE "XYZ".
       01 WS-B PIC X(3) VALUE "QQQ".
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           INITIALIZE WS-GRP
           DISPLAY "[" WS-A "]"
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           INITIALIZE WS-B REPLACING ALPHANUMERIC DATA BY WS-SRC
           DISPLAY WS-B
           DISPLAY WS-SRC
           STOP RUN.
