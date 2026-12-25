      *>--- conformance-case
      *> id: 2014-SR-8_4_5_2-1
      *> rules: [2014-SR-8.4.5.2-1, 2002-SR-8.4.5.2-1, SR-8.4.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.4.5.2 SR1, the same in §2002:8.4.5.2 SR1 and
      *> §2023:8.4.6.3 SR1: the name of a program without the common
      *> attribute "may be referenced only by statements included in that
      *> containing program or, if the program possesses the recursive
      *> attribute, in the program itself." S11P has neither attribute,
      *> so its own CALL "S11P" does not reach it, and no other program
      *> has that name: the ON EXCEPTION phrase is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11O.

       PROCEDURE DIVISION.
           CALL "S11P".

           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P.
       PROCEDURE DIVISION.
           CALL "S11P"
               ON EXCEPTION DISPLAY "SELF NOT IN SCOPE"
               NOT ON EXCEPTION DISPLAY "SELF REACHED"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM S11P.
       END PROGRAM S11O.
