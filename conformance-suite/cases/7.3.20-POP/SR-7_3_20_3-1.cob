      *>--- conformance-case
      *> id: SR-7_3_20_3-1
      *> rules: [SR-7.3.20.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR1 (POP directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Fails if POP of the SOURCE FORMAT directive is refused or
      *> restores nothing: the lines after it are read in free form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPDIR.
       PROCEDURE DIVISION.
       >>PUSH SOURCE
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE"
       >>POP SOURCE
000100     DISPLAY "FIXED"
      *    DISPLAY "BAD"
           STOP RUN.
