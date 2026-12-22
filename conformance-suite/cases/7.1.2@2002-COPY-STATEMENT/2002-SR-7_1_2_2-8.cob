      *>--- conformance-case
      *> id: 2002-SR-7_1_2_2-8
      *> rules: [2002-SR-7.1.2.2-8, 2014-SR-7.2.2.2-7,
      *>    2014-SR-7.2.2.2-8]
      *> accept: [2002, 2014]
      *> files: [MSGCPY.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR8 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTPT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY MSGCPY REPLACING ==PLACEHOLDER==
                                                             BY =="HELLO
      -    "WORLD"==.
           STOP RUN.
