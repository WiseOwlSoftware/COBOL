      *>--- conformance-case
      *> id: 2002-GR-12-p1
      *> rules: [2002-GR-12-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12 p1 (Environment division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the program names no computer-name of its own
      *> and writes SUITE-COMPUTER. ENVCOMP in SOURCE-COMPUTER and
      *> OBJECT-COMPUTER is a computer-name a conforming compiler may
      *> refuse; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENVDIV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
           DISPLAY "CONFIGURED"
           STOP RUN.
