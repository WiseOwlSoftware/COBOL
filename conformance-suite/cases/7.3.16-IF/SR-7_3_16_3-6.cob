      *>--- conformance-case
      *> id: SR-7_3_16_3-6
      *> rules: [SR-7.3.16.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.16.3 SR6 (IF directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       >>DEFINE FLAG AS 1
       PROCEDURE DIVISION.
       >>IF FLAG = 1
           DISPLAY "ONE"
           DISPLAY "TWO"
       >>IF FLAG = 2
           DISPLAY "BAD-NESTED"
       >>ELSE
           DISPLAY "NESTED"
       >>END-IF
       >>ELSE
           DISPLAY "BAD-ELSE"
       >>IF FLAG = 1
           DISPLAY "BAD-SKIPPED"
       >>END-IF
       >>END-IF
           DISPLAY "END"
           STOP RUN.
