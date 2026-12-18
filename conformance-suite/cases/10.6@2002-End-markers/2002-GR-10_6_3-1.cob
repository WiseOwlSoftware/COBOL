      *>--- conformance-case
      *> id: 2002-GR-10_6_3-1
      *> rules: [2002-GR-10.6.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.6.3 GR1 (End markers). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OUTER START"
           CALL "INNERP"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "INNER"
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
