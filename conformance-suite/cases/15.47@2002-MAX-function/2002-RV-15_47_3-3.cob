      *>--- conformance-case
      *> id: 2002-RV-15_47_3-3
      *> rules: [2002-RV-15.47.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47.3 RV3 (MAX function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXSZ.
       PROCEDURE DIVISION.
           DISPLAY "[" FUNCTION MAX("A" "A   ") "]".
           DISPLAY "[" FUNCTION MAX("A   " "A") "]".
           STOP RUN.
