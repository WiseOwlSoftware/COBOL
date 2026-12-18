      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p3
      *> rules: [2002-SR-8.4.5-p3]
      *> accept: [2002]
      *> files: [MSG.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p3 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY MSG.
       PROCEDURE DIVISION.
           DISPLAY "A " WS-MSG
           CALL "PROGB"
           STOP RUN.
       END PROGRAM PROGA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY MSG.
       PROCEDURE DIVISION.
           DISPLAY "B " WS-MSG
           EXIT PROGRAM.
       END PROGRAM PROGB.
