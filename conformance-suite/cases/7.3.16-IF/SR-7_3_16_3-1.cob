      *>--- conformance-case
      *> id: SR-7_3_16_3-1
      *> rules: [SR-7.3.16.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.16.3 SR1 (IF directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       PROCEDURE DIVISION.
       >>DEFINE X AS 3
       >>IF X = 3
           DISPLAY "YES"
       >>ELSE
           DISPLAY "NO"
       >>END-IF
       >>IF X > 5
           DISPLAY "BIG"
       >>END-IF
           DISPLAY "DONE"
           STOP RUN.
