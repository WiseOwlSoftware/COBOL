      *>--- conformance-case
      *> id: 2002-FMT-7_2_9_1
      *> rules: [2002-FMT-7.2.9.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.9.1 (DEFINE directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE MYVAR AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFTEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF MYVAR = 3
           DISPLAY "VAR IS 3"
       >>ELSE
           DISPLAY "VAR NOT 3"
       >>END-IF
       >>DEFINE MYVAR AS 7 OVERRIDE
       >>IF MYVAR = 7
           DISPLAY "VAR IS 7"
       >>ELSE
           DISPLAY "VAR NOT 7"
       >>END-IF
       >>DEFINE MYVAR AS OFF
       >>IF MYVAR IS DEFINED
           DISPLAY "STILL DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
