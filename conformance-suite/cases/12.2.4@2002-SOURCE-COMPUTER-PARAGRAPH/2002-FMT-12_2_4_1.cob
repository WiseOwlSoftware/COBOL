      *>--- conformance-case
      *> id: 2002-FMT-12_2_4_1
      *> rules: [2002-FMT-12.2.4.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.4.1 (SOURCE-COMPUTER paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The control of source-computer-debugging-without-period, which
      *> has the marked paragraph without the second period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
      D    DISPLAY "DEBUG LINE".
           DISPLAY "END".
           STOP RUN.
