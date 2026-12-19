      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-5
      *> rules: [2002-SR-13.16.38.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR5 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICABBR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC 9(2) VALUE 42.
       01 WS-C PICTURE 9(2) VALUE 42.
       01  WS-B-E PIC Z9.
       01  WS-C-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY WS-A.
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E.
           MOVE 123 TO WS-B.
           MOVE 123 TO WS-C.
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E.
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E.
           STOP RUN.
