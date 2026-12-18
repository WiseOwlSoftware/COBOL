      *>--- conformance-case
      *> id: 2002-SR-7_2_13_2-5
      *> rules: [2002-SR-7.2.13.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.13.2 SR5 (IF directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDIFT.
       PROCEDURE DIVISION.
       >>DEFINE SWVAL AS 1
       MAIN-PARA.
       >>IF SWVAL = 1
           DISPLAY "TRUE-BRANCH"
       >>ELSE
           DISPLAY "FALSE-BRANCH"
       >>END-IF
       >>IF SWVAL = 2
           DISPLAY "SECOND-TRUE"
       >>END-IF
           DISPLAY "AFTER"
           STOP RUN.
