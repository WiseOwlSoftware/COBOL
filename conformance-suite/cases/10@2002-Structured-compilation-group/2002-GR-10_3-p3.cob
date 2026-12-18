      *>--- conformance-case
      *> id: 2002-GR-10_3-p3
      *> rules: [2002-GR-10.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.3 p3 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "MIDP"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
           DISPLAY "MID START"
           CALL "INNERP"
           DISPLAY "MID END"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           CALL "SIBP"
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM MIDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBP IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           DISPLAY "SIB"
           EXIT PROGRAM.
       END PROGRAM SIBP.
       END PROGRAM OUTERP.
