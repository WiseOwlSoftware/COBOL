      *>--- conformance-case
      *> id: 2002-GR-8_2-p2
      *> rules: [2002-GR-8.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p2 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: 8.10
      *> Table 1 lists the SET statement's context-sensitive words as
      *> LC_ALL, LC_MONETARY, LC_NUMERIC, LC_TIME, LC_MESSAGES (low
      *> line), not LC-ALL etc; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCAT2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           SET LOCALE LC_MONETARY LC_NUMERIC LC_TIME LC_MESSAGES
               TO USER-DEFAULT
           DISPLAY "CATEGORIES ACCEPTED"
           STOP RUN.
