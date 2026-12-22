      *>--- conformance-case
      *> id: 2014-SR-8_4_5_2-1-2
      *> rules: [2014-SR-8.4.5.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.5.2 SR1 (Scope of names). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11O.

       PROCEDURE DIVISION.
           CALL "S11P".
           CALL "S11Q"
               ON EXCEPTION DISPLAY "Q NOT IN O SCOPE"
               NOT ON EXCEPTION DISPLAY "Q REACHED FROM O"
           END-CALL.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P.
       PROCEDURE DIVISION.
           CALL "S11Q".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11Q.
       PROCEDURE DIVISION.
           DISPLAY "IN Q".
           CALL "S11P"
               ON EXCEPTION DISPLAY "P NOT IN Q SCOPE"
               NOT ON EXCEPTION DISPLAY "P REACHED FROM Q"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM S11Q.
       END PROGRAM S11P.
       END PROGRAM S11O.
