      *>--- conformance-case
      *> id: 2002-GR-14_5_10-5
      *> rules: [2002-GR-14.5.10-5]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.10 GR5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> When a run unit that used SET LOCALE terminates, does this
      *> implementation reset the locale to the one in effect when the
      *> run unit was activated, and how is that documented? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCRST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY "LOCALE SET"
           DISPLAY "TERMINATING RUN UNIT"
           STOP RUN.
           DISPLAY "NOT REACHED".
