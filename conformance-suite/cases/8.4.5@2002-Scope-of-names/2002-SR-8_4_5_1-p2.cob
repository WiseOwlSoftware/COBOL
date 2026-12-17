      *>--- conformance-case
      *> id: 2002-SR-8_4_5_1-p2
      *> rules: [2002-SR-8.4.5.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.1 p2 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-ITEM PIC X(5) GLOBAL VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY G-ITEM
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY "INNER " G-ITEM
           CALL "DEEP"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEEP.
       PROCEDURE DIVISION.
           DISPLAY "DEEP " G-ITEM
           EXIT PROGRAM.
       END PROGRAM DEEP.
       END PROGRAM INNER.
       END PROGRAM OUTER.
