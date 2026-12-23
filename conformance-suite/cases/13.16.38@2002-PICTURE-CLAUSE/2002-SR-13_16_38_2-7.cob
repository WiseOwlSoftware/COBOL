      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-7
      *> rules: [2002-SR-13.16.38.2-7, 2014-SR-13.18.40.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR7 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCONST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N-X PIC X(5).
       01 LEN-CONST CONSTANT AS 5.
       01 WS-X PIC X(LEN-CONST).
       01 WS-N PIC 9(LEN-CONST).
       PROCEDURE DIVISION.
           MOVE "ABCDEFGH" TO WS-X
           MOVE 1234567 TO WS-N
           DISPLAY WS-X
           MOVE WS-N TO WS-N-X
           DISPLAY WS-N-X
           STOP RUN.
