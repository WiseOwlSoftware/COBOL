      *>--- conformance-case
      *> id: SR-13_18_44_3-12
      *> rules: [SR-13.18.44.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR12 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "1234".
       01 WS-B REDEFINES WS-A PIC 9(4).
       01  WS-B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           ADD 1 TO WS-B
           DISPLAY WS-A
           MOVE "0042" TO WS-A
           ADD WS-B TO WS-B
           DISPLAY WS-A
           STOP RUN.
