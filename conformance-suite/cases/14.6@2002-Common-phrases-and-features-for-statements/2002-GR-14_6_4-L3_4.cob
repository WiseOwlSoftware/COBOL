      *>--- conformance-case
      *> id: 2002-GR-14_6_4-L3_4
      *> rules: [2002-GR-14.6.4-L3.4, 2014-GR-14.7.4-L3.3]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4 GRL3.4 (Common phrases and features for
      *> statements). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDOVF.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A    PIC 9(4) VALUE 2500.
       01  B    PIC 99   VALUE 10.
       01  W    PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "START"
           COMPUTE W = B ** A * B ** A * B ** A
                       / B ** A / B ** A / B ** A
               NOT ON SIZE ERROR
                   DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           DISPLAY "END"
           STOP RUN.
