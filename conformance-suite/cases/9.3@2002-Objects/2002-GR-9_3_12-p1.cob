      *>--- conformance-case
      *> id: 2002-GR-9_3_12-p1
      *> rules: [2002-GR-9.3.12-p1, 2014-GR-9.3.12-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:9.3.12 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Arg.
       END CLASS Arg.
       IDENTIFICATION DIVISION.
       CLASS-ID. Gen USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Hello AS "Hello".
       PROCEDURE DIVISION.
           DISPLAY "EXPANDED CLASS WORKS".
       END METHOD Hello.
       END FACTORY.
       END CLASS Gen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Arg
           CLASS Gen
           CLASS GenArg EXPANDS Gen USING Arg.
       PROCEDURE DIVISION.
           INVOKE GenArg "Hello"
           STOP RUN.
       END PROGRAM MAINPROG.
