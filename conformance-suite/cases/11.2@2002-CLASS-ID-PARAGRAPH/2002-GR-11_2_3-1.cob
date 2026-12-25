      *>--- conformance-case
      *> id: 2002-GR-11_2_3-1
      *> rules: [2002-GR-11.2.3-1, 2014-GR-11.3.3-1,
      *>    2014-GR-8.3.1.1.1-p8, 2002-FMT-11.2.1, 2014-FMT-11.3.1,
      *>    2002-GR-8.3.1.1.1-p8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:11.2.3 GR1 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS LOCALNM AS "EXTCLS".
       PROCEDURE DIVISION.
           INVOKE LOCALNM "SAYHI"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       CLASS-ID. INNERCLS AS "EXTCLS".
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYHI.
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM EXTCLS".
       END METHOD SAYHI.
       END FACTORY.
       END CLASS INNERCLS.
