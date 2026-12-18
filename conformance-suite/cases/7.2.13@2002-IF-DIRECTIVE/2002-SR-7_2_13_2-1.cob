      *>--- conformance-case
      *> id: 2002-SR-7_2_13_2-1
      *> rules: [2002-SR-7.2.13.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.13.2 SR1 (IF directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE CV-VAL AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF CV-VAL = 5
           DISPLAY "VAL IS 5"
       >>ELSE
           DISPLAY "VAL IS NOT 5"
       >>END-IF
       >>IF CV-VAL > 7
           DISPLAY "BIG"
       >>ELSE
           DISPLAY "SMALL"
       >>END-IF
           STOP RUN.
