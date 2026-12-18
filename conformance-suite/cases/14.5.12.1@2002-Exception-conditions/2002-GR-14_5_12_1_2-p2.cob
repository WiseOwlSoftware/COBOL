      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_2-p2
      *> rules: [2002-GR-14.5.12.1.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.2 p2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: When checking is not enabled and a fatal exception
      *> condition (e.g. a constant divide by zero) is detectable at
      *> compile time, does the implementation detect it and decline to
      *> produce executable code, and under what circumstances? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           DIVIDE D INTO 5 GIVING Q
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           DISPLAY Q
           STOP RUN.
