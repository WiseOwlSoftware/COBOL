      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_7
      *> rules: [2002-GR-8.2-T1.7]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 Table 1 row 7 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability: DISPLAY WS-N shows an unedited numeric
      *> item, whose device form is the implementor's. Only acceptance
      *> of SET LOCALE LC_ALL TO SYSTEM-DEFAULT/USER-DEFAULT is
      *> portable; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCALLW.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY "LC_ALL ACCEPTED"
           STOP RUN.
