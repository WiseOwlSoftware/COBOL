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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCAT2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC-ALL TO SYSTEM-DEFAULT
           SET LOCALE LC-MONETARY LC-NUMERIC LC-TIME LC-MESSAGES
               TO USER-DEFAULT
           DISPLAY "CATEGORIES ACCEPTED"
           STOP RUN.
