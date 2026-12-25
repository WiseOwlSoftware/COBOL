      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-2-2
      *> rules: [2002-SR-8.4.5.2-2, 2014-SR-8.4.5.2-2, SR-8.4.6.3-2,
      *>    1985-SR-X.1.3.8.1-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.2 SR2 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The same rule is §1985:X.1.3.8.1 SR2 and §2023:8.4.6.3 SR2: CC
      *> is directly contained in MM, so its name may be referenced in
      *> MM and in NN, which MM contains, and not in OUTERP, which
      *> contains MM. Fails if a CALL searches the programs at every
      *> level below the caller.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       P-1.
           CALL "MM"
           CALL "CC"
               ON EXCEPTION DISPLAY "CC NOT VISIBLE FROM OUTERP"
               NOT ON EXCEPTION DISPLAY "CC VISIBLE FROM OUTERP"
           END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MM.
       PROCEDURE DIVISION.
       P-1.
           CALL "NN"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CC IS COMMON.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "IN CC"
           EXIT PROGRAM.
       END PROGRAM CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NN.
       PROCEDURE DIVISION.
       P-1.
           CALL "CC"
           EXIT PROGRAM.
       END PROGRAM NN.
       END PROGRAM MM.
       END PROGRAM OUTERP.
