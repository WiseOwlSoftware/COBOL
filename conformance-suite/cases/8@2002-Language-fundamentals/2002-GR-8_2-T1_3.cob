      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_3
      *> rules: [2002-GR-8.2-T1.3, 2014-FMT-14.9.35.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.2 Table 1 row 3 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMSG2.
       PROCEDURE DIVISION.
           SET LOCALE LC_MESSAGES TO SYSTEM-DEFAULT
           DISPLAY "CATEGORY LC_MESSAGES ACCEPTED"
           STOP RUN.
