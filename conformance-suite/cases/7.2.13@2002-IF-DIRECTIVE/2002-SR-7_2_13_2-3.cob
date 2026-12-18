      *>--- conformance-case
      *> id: 2002-SR-7_2_13_2-3
      *> rules: [2002-SR-7.2.13.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.13.2 SR3 (IF directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE MYVAR AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ELSETEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF MYVAR = 1
           DISPLAY "FIRST THEN"
       >>ELSE
           DISPLAY "FIRST ELSE"
       >>END-IF
       >>IF MYVAR = 2
           DISPLAY "SECOND THEN"
       >>ELSE
           DISPLAY "SECOND ELSE"
       >>END-IF
           DISPLAY "DONE"
           STOP RUN.
