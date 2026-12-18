      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-2
      *> rules: [2002-SR-8.4.5.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.2 SR2 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           CALL "SIBC"
           CALL "COMB"
           DISPLAY "BACK IN OUTER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMB IS COMMON.
       PROCEDURE DIVISION.
           DISPLAY "IN COMB"
           EXIT PROGRAM.
       END PROGRAM COMB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBC.
       PROCEDURE DIVISION.
           DISPLAY "IN SIBC"
           CALL "COMB"
           DISPLAY "SIBC AFTER CALL"
           EXIT PROGRAM.
       END PROGRAM SIBC.
       END PROGRAM OUTERP.
