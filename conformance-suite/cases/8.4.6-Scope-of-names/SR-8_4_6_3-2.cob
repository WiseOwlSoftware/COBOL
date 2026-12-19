      *>--- conformance-case
      *> id: SR-8_4_6_3-2
      *> rules: [SR-8.4.6.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.6.3 SR2 (Scope of names). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "SIBA"
           DISPLAY "OUTER END"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBA.
       PROCEDURE DIVISION.
           DISPLAY "SIBA START"
           CALL "COMMONPROG"
           DISPLAY "SIBA END"
           GOBACK.
       END PROGRAM SIBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMONPROG IS COMMON.
       PROCEDURE DIVISION.
           DISPLAY "COMMON CALLED"
           GOBACK.
       END PROGRAM COMMONPROG.
       END PROGRAM OUTERP.
