      *>--- conformance-case
      *> id: SR-13_18_27_3-4
      *> rules: [SR-13.18.27.3-4, 2014-SR-13.18.27.2-1,
      *>    SR-13.18.27.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR4 (GLOBAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC X(5) GLOBAL VALUE "HELLO".
       PROCEDURE DIVISION.
           CALL "INNERPGM"
           DISPLAY WS-VAL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       PROCEDURE DIVISION.
           DISPLAY WS-VAL
           MOVE "WORLD" TO WS-VAL
           GOBACK.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
