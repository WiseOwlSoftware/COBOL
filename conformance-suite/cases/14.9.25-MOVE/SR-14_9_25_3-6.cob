      *>--- conformance-case
      *> id: SR-14_9_25_3-6
      *> rules: [SR-14.9.25.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.25.3 SR6 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVZER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALNUM PIC X(3) VALUE "ABC".
       01 WS-ALPHA PIC A(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO WS-ALNUM
           MOVE SPACE TO WS-ALPHA
           DISPLAY "[" WS-ALNUM "]"
           DISPLAY "[" WS-ALPHA "]"
           MOVE "QRS" TO WS-ALPHA
           DISPLAY "[" WS-ALPHA "]"
           STOP RUN.
