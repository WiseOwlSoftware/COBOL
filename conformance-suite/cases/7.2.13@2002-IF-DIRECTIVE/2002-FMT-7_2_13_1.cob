      *>--- conformance-case
      *> id: 2002-FMT-7_2_13_1
      *> rules: [2002-FMT-7.2.13.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.13.1 (IF directive). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE VAR1 AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF VAR1 = 3
           DISPLAY "TRUE BRANCH"
       >>ELSE
           DISPLAY "FALSE BRANCH"
       >>END-IF
       >>IF VAR1 > 5
           DISPLAY "BIG"
       >>ELSE
           DISPLAY "SMALL"
       >>END-IF
           STOP RUN.
