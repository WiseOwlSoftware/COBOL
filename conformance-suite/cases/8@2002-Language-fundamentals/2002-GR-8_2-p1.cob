      *>--- conformance-case
      *> id: 2002-GR-8_2-p1
      *> rules: [2002-GR-8.2-p1, 2014-FMT-14.9.35.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p1 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_COLLATE TO SYSTEM-DEFAULT
           SET LOCALE LC_CTYPE TO SYSTEM-DEFAULT
           SET LOCALE LC_MESSAGES TO SYSTEM-DEFAULT
           SET LOCALE LC_MONETARY TO SYSTEM-DEFAULT
           SET LOCALE LC_NUMERIC TO SYSTEM-DEFAULT
           SET LOCALE LC_TIME TO SYSTEM-DEFAULT
           DISPLAY "CATEGORIES SET"
           STOP RUN.
