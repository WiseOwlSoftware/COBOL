      *>--- conformance-case
      *> id: 2002-GR-7_2_18_2-1
      *> rules: [2002-GR-7.2.18.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.18.2 GR1 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: text following >>SOURCE FORMAT IS FREE shall
      *> be treated as free form until a subsequent SOURCE FORMAT
      *> directive; FIXED restores fixed form; what the text leaves to
      *> the implementor, which this test does not show: The suite's
      *> lint reports from 6.3.1 that margin R of free form is
      *> implementor-defined (not in the text given), so a free-form
      *> line running past column 72 may exceed a conforming compiler's
      *> line; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCFMT.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE"
 "-TAIL"
  DISPLAY "FREE AGAIN"
>>SOURCE FORMAT IS FIXED
000700     DISPLAY "FIXED FORM"
000800     STOP RUN.
