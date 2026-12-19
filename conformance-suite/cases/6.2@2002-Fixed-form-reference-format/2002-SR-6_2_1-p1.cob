      *>--- conformance-case
      *> id: 2002-SR-6_2_1-p1
      *> rules: [2002-SR-6.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.1 p1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000300 IDENTIFICATION DIVISION.
000100 PROGRAM-ID. SEQTEST.
ABC"D* DATA DIVISION.
000100 WORKING-STORAGE SECTION.
%$#@!? 01 WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
zzzzzz     ADD 2 TO WS-N.
000100     DISPLAY "SEQ OK".
           MOVE WS-N TO WS-N-E
999999     DISPLAY WS-N-E.
-*/D.      STOP RUN.
