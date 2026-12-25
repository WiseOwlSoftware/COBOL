      *>--- conformance-case
      *> id: 2002-SR-8_4_5_1-p1
      *> rules: [2002-SR-8.4.5.1-p1, 2014-GR-8.4.5.1-2,
      *>    2014-GR-8.4.5.1-1, 2014-SR-8.4.5.1-p1, 2002-GR-8.4.5.1-1,
      *>    2002-GR-8.4.5.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.1 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) GLOBAL VALUE "GLOBL".
       PROCEDURE DIVISION.
           CALL "MIDDLE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDDLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "MIDDL".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           CALL "INNER"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY WS-X
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM MIDDLE.
       END PROGRAM OUTER.
