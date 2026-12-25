      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_40
      *> rules: [2002-GR-14.5.12.1.5-T14.40, 2014-GR-14.6.12.1.5-T14.50,
      *>    2002-GR-14.8.28.3-1, 2014-GR-14.9.28.3-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 40 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-LOCALE-INVALID is fatal and no declarative applies, so the
      *> run unit ends at the RAISE: §2014:14.9.28.3 GR1
      *> (§2002:14.8.28.3 GR1) lets it go on when "the exception
      *> condition is nonfatal". Fails with AFTER if it goes on for
      *> every condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCINV.
       >>TURN EC-LOCALE-INVALID CHECKING ON
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-LOCALE-INVALID
           DISPLAY "AFTER"
           STOP RUN.
