      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-27
      *> rules: [2002-SR-13.16.61.2-27]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR27 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR28
      *> b): for alphanumeric literal-5 with a known runtime collating
      *> sequence, literal-5 shall be less than literal-6; 'A' THRU 'C'
      *> depends on the native sequence; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSR27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC X VALUE 'B'.
           88  OK-CODES VALUES 'A' 'B' 'C' VALID.
           88  IS-B VALUE 'B'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF IS-B
              DISPLAY 'B'
           ELSE
              DISPLAY 'NOT B'
           END-IF
           STOP RUN.
