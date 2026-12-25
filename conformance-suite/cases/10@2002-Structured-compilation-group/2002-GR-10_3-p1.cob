      *>--- conformance-case
      *> id: 2002-GR-10_3-p1
      *> rules: [2002-GR-10.3-p1, 2014-GR-10.4-p1, 2014-GR-10.3-p1,
      *>    2002-GR-10.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:10.3 p1 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       PROCEDURE DIVISION.
           DISPLAY "OUTER"
           CALL "MIDPGM"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDPGM.
       PROCEDURE DIVISION.
           DISPLAY "MID"
           CALL "INNPGM"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNPGM.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           EXIT PROGRAM.
       END PROGRAM INNPGM.
       END PROGRAM MIDPGM.
       END PROGRAM OUTERPGM.
