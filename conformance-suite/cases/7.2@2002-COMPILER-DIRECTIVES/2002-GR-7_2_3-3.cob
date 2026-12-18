      *>--- conformance-case
      *> id: 2002-GR-7_2_3-3
      *> rules: [2002-GR-7.2.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.3 GR3 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE LVL AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPDIR.
       PROCEDURE DIVISION.
       >>IF LVL = 3
           DISPLAY "STANDARD DIRECTIVES ONLY"
       >>ELSE
           DISPLAY "WRONG BRANCH"
       >>END-IF
           DISPLAY "DONE"
           STOP RUN.
