      *>--- conformance-case
      *> id: 2002-SR-7_2_19_2-1
      *> rules: [2002-SR-7.2.19.2-1, 2014-SR-7.3.20.2-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:7.2.19.2 SR1 (TURN directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: SR1:
      *> 'Any user-defined word beginning with the COBOL characters
      *> 'EC-' is interpreted as an exception-name-1 rather than as
      *> file-name-1.' The test names only one word; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       >>TURN EC-I-O EC-SIZE CHECKING ON
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "EC-SIZE RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           ADD 1 TO A
           DISPLAY "NOT RAISED"
           STOP RUN.
