      *>--- conformance-case
      *> id: 2002-GR-7_2-p1
      *> rules: [2002-GR-7.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2 p1 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE MYVAR AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       PROCEDURE DIVISION.
       >>IF MYVAR = 2
           DISPLAY "VAR IS TWO"
       >>ELSE
           DISPLAY "VAR IS NOT TWO"
       >>END-IF
       >>IF MYVAR = 3
           DISPLAY "VAR IS THREE"
       >>ELSE
           DISPLAY "VAR IS NOT THREE"
       >>END-IF
           DISPLAY "DONE"
           STOP RUN.
