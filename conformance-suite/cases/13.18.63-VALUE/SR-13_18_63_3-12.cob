      *>--- conformance-case
      *> id: SR-13_18_63_3-12
      *> rules: [SR-13.18.63.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR12 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A            PIC X(4) VALUE "ABCD".
       01  WS-B REDEFINES WS-A.
           05  WS-B1       PIC X(2).
           05  WS-B2       PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-B1
           DISPLAY WS-B2
           MOVE "XY" TO WS-B2
           DISPLAY WS-A
           STOP RUN.
