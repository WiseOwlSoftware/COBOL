      *>--- conformance-case
      *> id: FMT-7_3_11_2
      *> rules: [FMT-7.3.11.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.11.2 (DEFINE directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFTEST.
       PROCEDURE DIVISION.
       >>DEFINE CV-A AS 5
       >>DEFINE CV-B AS CV-A + 1
       >>IF CV-B = 6
           DISPLAY "B IS SIX"
       >>ELSE
           DISPLAY "B NOT SIX"
       >>END-IF
       >>DEFINE CV-A AS 9 OVERRIDE
       >>IF CV-A = 9
           DISPLAY "A IS NINE"
       >>ELSE
           DISPLAY "A NOT NINE"
       >>END-IF
       >>DEFINE CV-A OFF
       >>IF CV-A IS DEFINED
           DISPLAY "A DEFINED"
       >>ELSE
           DISPLAY "A UNDEFINED"
       >>END-IF
           STOP RUN.
