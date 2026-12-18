      *>--- conformance-case
      *> id: 2002-GR-8_4_5-p1
      *> rules: [2002-GR-8.4.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p1 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           DISPLAY X
           CALL "INNERP"
           DISPLAY X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY X
           MOVE "CHGED" TO X
           DISPLAY X
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
