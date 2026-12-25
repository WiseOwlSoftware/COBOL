      *>--- conformance-case
      *> id: 2002-FMT-11_8_1
      *> rules: [2002-FMT-11.8.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:11.8.1 (OPTIONS paragraph). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995). The two clauses stand in one paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTTEST.
       OPTIONS.
           ARITHMETIC IS NATIVE
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION.
       PROCEDURE DIVISION.
           DISPLAY "OPTIONS OK".
           STOP RUN.
