      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-2-2
      *> rules: [2002-SR-8.4.5.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.2 SR2 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           CALL "MM"
           CALL "CC"
               ON EXCEPTION DISPLAY "CC NOT VISIBLE FROM OUTERP"
               NOT ON EXCEPTION DISPLAY "CC VISIBLE FROM OUTERP"
           END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MM.
       PROCEDURE DIVISION.
           CALL "NN"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CC IS COMMON.
       PROCEDURE DIVISION.
           DISPLAY "IN CC"
           EXIT PROGRAM.
       END PROGRAM CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NN.
       PROCEDURE DIVISION.
           CALL "CC"
           EXIT PROGRAM.
       END PROGRAM NN.
       END PROGRAM MM.
       END PROGRAM OUTERP.
