      *>--- conformance-case
      *> id: 2002-GR-8_4_5_1-1
      *> rules: [2002-GR-8.4.5.1-1, 2014-GR-8.4.5.1-1,
      *>    2014-SR-8.4.5.1-p2, 2002-SR-8.4.5.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.1 GR1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL PIC X(6) VALUE "GLOBAL".
       PROCEDURE DIVISION.
           CALL "MID".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M GLOBAL PIC X(6) VALUE "MIDDLE".
       PROCEDURE DIVISION.
           CALL "INNER".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC X(5) VALUE "LOCAL".
       PROCEDURE DIVISION.
           DISPLAY L.
           DISPLAY M.
           DISPLAY G.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM MID.
       END PROGRAM OUTER.
