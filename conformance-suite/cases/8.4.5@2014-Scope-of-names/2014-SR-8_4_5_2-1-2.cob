      *>--- conformance-case
      *> id: 2014-SR-8_4_5_2-1-2
      *> rules: [2002-SR-8.4.5.2-1, 2014-SR-8.4.5.2-1, SR-8.4.6.3-1,
      *>    1985-SR-X.1.3.8.1-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.3 SR1 (§2002:8.4.5.2 SR1, §2014:8.4.5.2 SR1,
      *> §1985:X.1.3.8.1 SR1): the
      *> name of a program without the common attribute that is directly
      *> contained within another program "may be referenced only by
      *> statements included in that containing program". S11Q is
      *> directly contained in S11P, which S11O contains: the CALL in
      *> S11P reaches it, and the CALL in S11O, two levels up, does
      *> not. S11P is contained in S11O, so the CALL "S11P" in S11Q
      *> does not reach it. No other program has these names, so the
      *> ON EXCEPTION phrase is executed. Fails if a program finds the
      *> programs at every level below it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11O.

       PROCEDURE DIVISION.
       P-1.
           CALL "S11P".
           CALL "S11Q"
               ON EXCEPTION DISPLAY "Q NOT IN O SCOPE"
               NOT ON EXCEPTION DISPLAY "Q REACHED FROM O"
           END-CALL.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P.
       PROCEDURE DIVISION.
       P-1.
           CALL "S11Q".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11Q.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "IN Q".
           CALL "S11P"
               ON EXCEPTION DISPLAY "P NOT IN Q SCOPE"
               NOT ON EXCEPTION DISPLAY "P REACHED FROM Q"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM S11Q.
       END PROGRAM S11P.
       END PROGRAM S11O.
