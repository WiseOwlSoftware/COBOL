      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_64-legal
      *> rules: [2002-RV-15.5-T22.64]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 64 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 22 row 64: STANDARD-COMPARE returns 'A
      *> character indicating the result of comparing argument-1 to
      *> argument-2 using the ordering specified by argument-3'; what
      *> the text leaves to the implementor, which this test does not
      *> show: B.3 item 8: STANDARD-COMPARE 'dependent upon an
      *> implementation of ISO/IEC 14651:2001... set the
      *> EC-ORDER-NOT-SUPPORTED exception condition to exist when
      *> support is not provided'. Whether a result exists at all is
      *> left open (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-8); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(3) VALUE "ABC".
       01 WS-B    PIC X(3) VALUE "ABC".
       01 WS-R    PIC X(1) VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE (WS-A WS-B) TO WS-R
           DISPLAY "DONE"
           STOP RUN.
