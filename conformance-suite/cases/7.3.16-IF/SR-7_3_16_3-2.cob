      *>--- conformance-case
      *> id: SR-7_3_16_3-2
      *> rules: [SR-7.3.16.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.16.3 SR2 (IF directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE VAR1 AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       PROCEDURE DIVISION.
       >>IF VAR1 = 1
           DISPLAY "TEXT1 SELECTED"
       >>ELSE
           DISPLAY "TEXT2 SELECTED"
       >>END-IF
           DISPLAY "DONE"
           STOP RUN.
