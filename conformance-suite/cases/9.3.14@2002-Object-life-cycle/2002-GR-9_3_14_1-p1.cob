      *>--- conformance-case
      *> id: 2002-GR-9_3_14_1-p1
      *> rules: [2002-GR-9.3.14.1-p1, 2014-GR-9.3.14.1-p1,
      *>    2002-FMT-10.5.1, 2002-FMT-11.1.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.3.14.1 p1 (Object life cycle). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       PROCEDURE DIVISION.
           INVOKE COUNTER "BUMP"
           INVOKE COUNTER "BUMP"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "COUNT " CNT-E
           .
       END METHOD BUMP.
       END FACTORY.
       END CLASS COUNTER.
