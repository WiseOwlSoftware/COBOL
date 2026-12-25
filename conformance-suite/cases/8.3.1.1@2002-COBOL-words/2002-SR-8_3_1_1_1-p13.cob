      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p13
      *> rules: [2002-SR-8.3.1.1.1-p13, 2014-SR-8.3.1.1.1-L3.3,
      *>    2014-SR-8.3.1.1.1-p13, 2002-SR-8.3.1.1.1-L3.3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 p13 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBX"
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB-PROG AS "SUBX".
       PROCEDURE DIVISION.
           DISPLAY "IN SUBX"
           EXIT PROGRAM.
       END PROGRAM SUB-PROG.
