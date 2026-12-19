      *>--- conformance-case
      *> id: SR-13_16_3-5
      *> rules: [SR-13.16.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR5 (Data description entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTRDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC EXTERNAL.
           05  EXT-A          PIC X(4).
           05  EXT-B REDEFINES EXT-A PIC 9(4).
       01  WS-SUM             PIC 9(4).
       01  EXT-B-E PIC ZZZ9.
       01  WS-SUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE "1234" TO EXT-A
           MOVE EXT-B TO EXT-B-E
           DISPLAY EXT-B-E
           ADD 1 TO EXT-B GIVING WS-SUM
           MOVE WS-SUM TO WS-SUM-E
           DISPLAY WS-SUM-E
           MOVE 42 TO EXT-B
           DISPLAY EXT-A
           STOP RUN.
