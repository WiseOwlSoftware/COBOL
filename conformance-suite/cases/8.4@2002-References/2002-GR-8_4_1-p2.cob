      *>--- conformance-case
      *> id: 2002-GR-8_4_1-p2
      *> rules: [2002-GR-8.4.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1 p2 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           CALL "INNERPGM"
           DISPLAY WS-NAME
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           EXIT PROGRAM.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
