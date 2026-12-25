      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-p1-legal
      *> rules: [2002-SR-8.4.5.2-p1, 2014-SR-8.4.5-p2,
      *>    2014-SR-8.4.5.2-p1, 2002-SR-8.4.5-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.2 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERA"
           CALL "INNERB"
           CANCEL "INNERA"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERA.
       PROCEDURE DIVISION.
       A-PARA.
           DISPLAY "A"
           EXIT PROGRAM.
       END PROGRAM INNERA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERB.
       PROCEDURE DIVISION.
       B-PARA.
           DISPLAY "B"
           EXIT PROGRAM.
       END PROGRAM INNERB.
       END PROGRAM OUTERPGM.
