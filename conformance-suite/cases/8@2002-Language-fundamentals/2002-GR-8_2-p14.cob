      *>--- conformance-case
      *> id: 2002-GR-8_2-p14
      *> rules: [2002-GR-8.2-p14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p14 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 8.2 p14: LC_ALL may include categories and
      *> cultural elements not used by COBOL; the program can show only
      *> that SET LOCALE LC_ALL is accepted and runs; what the text
      *> leaves to the implementor, which this test does not show: 8.2
      *> p7: 'The implementor shall specify the manner in which the
      *> system default locale is defined'. What LC_ALL holds, extra
      *> categories included, is the implementor's and the system's, so
      *> no output shows it; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      * LC_ALL may hold more than COBOL uses; the form is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCALL.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           DISPLAY "LC_ALL SET"
           STOP RUN.
