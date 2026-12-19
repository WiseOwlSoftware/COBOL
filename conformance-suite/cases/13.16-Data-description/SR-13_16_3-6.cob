      *>--- conformance-case
      *> id: SR-13_16_3-6
      *> rules: [SR-13.16.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR6 (Data description entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REC GLOBAL.
          05 G-NAME PIC X(5) VALUE "HELLO".
          05 G-NUM  PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
           CALL "INNER"
           DISPLAY G-NAME
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-NUM-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE G-NUM TO G-NUM-E
           DISPLAY G-NAME " " G-NUM-E
           MOVE "WORLD" TO G-NAME
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
