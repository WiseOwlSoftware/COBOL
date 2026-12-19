      *>--- conformance-case
      *> id: SR-7_3_16_3-4
      *> rules: [SR-7.3.16.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.16.3 SR4 (IF directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE X AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF X = 1
           DISPLAY "A"
       >>ELSE
           DISPLAY "B"
       >>END-IF
       >>IF X = 2
           DISPLAY "C"
       >>ELSE
           DISPLAY "D"
       >>END-IF
           STOP RUN.
