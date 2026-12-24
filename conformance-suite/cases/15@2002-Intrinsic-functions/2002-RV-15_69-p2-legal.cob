      *>--- conformance-case
      *> id: 2002-RV-15_69-p2-legal
      *> rules: [2002-RV-15.69-p2, 2014-RV-15.79-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-8, 2014-A.3-19]
      *> source-format: fixed
      *>---
      *> §2002:15.69 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 15.69 is STANDARD-COMPARE: 'The function type is
      *> alphanumeric.' The test exercises CURRENT-DATE and
      *> WHEN-COMPILED and compares W-MM >= "01" in the native sequence;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3: 'The STANDARD-COMPARE intrinsic function ...
      *> dependent upon an implementation of ISO/IEC 14651:2001. The
      *> implementor is required to accept the syntax and set the
      *> EC-ORDER-NOT-SUPPORTED exception'. Its value is unsettled
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-8); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-R      PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE ("A" "A") (1:1) TO W-R
           DISPLAY "STANDARD-COMPARE ACCEPTED"
           STOP RUN.
