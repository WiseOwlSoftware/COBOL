      *>--- conformance-case
      *> id: SR-10_7_3-1
      *> rules: [SR-10.7.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:10.7.3 SR1 (End markers). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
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
           GOBACK.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
