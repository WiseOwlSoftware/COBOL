      *>--- conformance-case
      *> id: SR-13_16_3-7
      *> rules: [SR-13.16.3-7, GR-14.6.1-p4, 2014-SR-13.16.2-7,
      *>    2014-GR-14.6.1-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR7 (Data description entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G PIC X(5) GLOBAL VALUE "HELLO".
       01 WS-E PIC 9(3) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE 123 TO WS-E
           CALL "INNERP"
           DISPLAY WS-G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-E PIC 9(3) EXTERNAL.
       01  WS-E-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY WS-G
           MOVE WS-E TO WS-E-E
           DISPLAY WS-E-E
           MOVE "WORLD" TO WS-G
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
