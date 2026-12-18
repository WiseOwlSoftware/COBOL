      *>--- conformance-case
      *> id: 2002-SR-10_6_2-3
      *> rules: [2002-SR-10.6.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.6.2 SR3 (End markers). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNERPGM"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       PROCEDURE DIVISION.
           DISPLAY "INNER RUN"
           EXIT PROGRAM.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
