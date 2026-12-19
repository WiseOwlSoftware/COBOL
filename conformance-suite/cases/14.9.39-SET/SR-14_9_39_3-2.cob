      *>--- conformance-case
      *> id: SR-14_9_39_3-2
      *> rules: [SR-14.9.39.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR2 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LETTERS     PIC X(5) VALUE "ABCDE".
       01  WS-TABLE REDEFINES WS-LETTERS.
           05  WS-ELEM    PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  WS-SAVE        USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3
           SET WS-SAVE TO IX
           SET IX TO 1
           DISPLAY WS-ELEM (IX)
           SET IX TO WS-SAVE
           DISPLAY WS-ELEM (IX)
           SET IX UP BY 1
           DISPLAY WS-ELEM (IX)
           STOP RUN.
