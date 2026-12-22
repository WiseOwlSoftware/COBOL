      *>--- conformance-case
      *> id: 2002-GR-8_4_5_1-3
      *> rules: [2002-GR-8.4.5.1-3, 2014-GR-8.4.4-p5, 2014-GR-8.4.5.1-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.1 GR3 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "OUTER" GLOBAL.
       PROCEDURE DIVISION.
           CALL "INNERP"
           CALL "INNER2"
           DISPLAY X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY X
           EXIT PROGRAM.
       END PROGRAM INNERP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER2.
       PROCEDURE DIVISION.
           DISPLAY X
           EXIT PROGRAM.
       END PROGRAM INNER2.
       END PROGRAM OUTERP.
