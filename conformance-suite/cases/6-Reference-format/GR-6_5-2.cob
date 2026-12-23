      *>--- conformance-case
      *> id: GR-6_5-2
      *> rules: [GR-6.5-2, GR-6.2.2-T1.4, GR-6.5-p1, GR-6.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:6.5 GR2 (Reference format). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTBLK.
       PROCEDURE DIVISION.
           DISPLAY "A"
      *    DISPLAY "B"

           DISPLAY "X"
      *        "Y"

               "Z"
           STOP RUN.
