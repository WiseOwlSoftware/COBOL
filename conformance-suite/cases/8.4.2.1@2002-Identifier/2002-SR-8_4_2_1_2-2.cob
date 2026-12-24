      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-2
      *> rules: [2002-SR-8.4.2.1.2-2, 2014-SR-8.4.2.1.2-2,
      *>    SR-8.4.3.1.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.1.2 SR2 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:8.4.3.1.3 SR2 is the same rule. Fails if a
      *> function-identifier is refused as an identifier, or its value
      *> is another one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIDT.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION UPPER-CASE ("abc") (1:2).
           DISPLAY FUNCTION REVERSE ("xyz").
           STOP RUN.
