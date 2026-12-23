      *>--- conformance-case
      *> id: 2002-GR-14-p1
      *> rules: [2002-GR-14-p1, 2014-GR-14.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14 p1 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDIV.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SHOW-PARA
           DISPLAY "MAIN DONE"
           STOP RUN.
       SHOW-PARA.
           DISPLAY "SHOW EXECUTED".
