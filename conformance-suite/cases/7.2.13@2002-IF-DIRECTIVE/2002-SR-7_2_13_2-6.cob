      *>--- conformance-case
      *> id: 2002-SR-7_2_13_2-6
      *> rules: [2002-SR-7.2.13.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.13.2 SR6 (IF directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       >>DEFINE X AS 1
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF X = 1
       >>DEFINE Y AS 2
           DISPLAY "A"
           DISPLAY "B"
       >>ELSE
       >>DEFINE Y AS 3
           DISPLAY "C"
       >>END-IF
       >>IF Y = 2
           DISPLAY "Y2"
       >>ELSE
           DISPLAY "Y3"
       >>END-IF
           STOP RUN.
