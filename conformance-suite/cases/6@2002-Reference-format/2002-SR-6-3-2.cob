      *>--- conformance-case
      *> id: 2002-SR-6-3-2
      *> rules: [2002-SR-6-3, 2014-SR-6.1-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6 SR3 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F255Z.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
DISPLAY "A"                                                                                                                                                                                                                                                 "Z"
STOP RUN.
