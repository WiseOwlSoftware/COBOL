      *>--- conformance-case
      *> id: 2014-SR-8_4_5_2-2-3
      *> rules: [2014-SR-8.4.5.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.5.2 SR2 (Scope of names). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11O.

       PROCEDURE DIVISION.
           CALL "S11P".

           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           CALL "S11P"
               ON EXCEPTION DISPLAY "SELF NOT IN SCOPE"
               NOT ON EXCEPTION DISPLAY "SELF REACHED"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM S11P.
       END PROGRAM S11O.
