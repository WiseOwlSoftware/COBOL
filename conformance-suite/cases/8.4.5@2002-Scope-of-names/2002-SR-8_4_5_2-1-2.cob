      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-1-2
      *> rules: [2002-SR-8.4.5.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.2 SR1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           CALL "AA"
           CALL "BB"
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AA.
       PROCEDURE DIVISION.
           DISPLAY "IN AA"
           EXIT PROGRAM.
       END PROGRAM AA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BB.
       PROCEDURE DIVISION.
           DISPLAY "IN BB"
           CALL "AA"
               ON EXCEPTION DISPLAY "AA NOT VISIBLE FROM BB"
               NOT ON EXCEPTION DISPLAY "AA VISIBLE FROM BB"
           END-CALL
           EXIT PROGRAM.
       END PROGRAM BB.
       END PROGRAM OUTERP.
