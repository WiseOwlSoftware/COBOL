      *>--- conformance-case
      *> id: 2002-GR-11_9_3-1-2
      *> rules: [2002-GR-11.9.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:11.9.3 GR1 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:11.9.3 GR1 draft: program-name-1 names the program;
      *> literal-1, if specified, is the name externalized to the
      *> operating environment, so CALL "EXTSUB" reaches the program
      *> whose PROGRAM-ID is INNER-ONE AS "EXTSUB" (a separately
      *> compiled-style sibling in the group, not contained).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "EXTSUB"
               ON EXCEPTION DISPLAY "MISSED EXTSUB"
           END-CALL
           DISPLAY "MAIN DONE"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER-ONE AS "EXTSUB".
       PROCEDURE DIVISION.
           DISPLAY "IN INNER-ONE"
           GOBACK.
       END PROGRAM INNER-ONE.
