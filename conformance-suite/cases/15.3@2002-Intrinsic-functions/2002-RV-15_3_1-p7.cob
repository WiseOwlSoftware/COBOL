      *>--- conformance-case
      *> id: 2002-RV-15_3_1-p7
      *> rules: [2002-RV-15.3.1-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 p7 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 15.3.1 p7: a numeric or integer function without
      *> an equivalent arithmetic expression returns an
      *> implementor-defined value "unless otherwise specified in the
      *> function definition"; what the text leaves to the implementor,
      *> which this test does not show: "its returned value is
      *> implementor-defined unless otherwise specified" leaves the
      *> value of any such function open. Only functions whose
      *> definitions fix the value (MAX, LENGTH, INTEGER) give portable
      *> output. Also the test DISPLAYs unedited numeric items; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC -(3)9.
       01 WS-B PIC -(3)9.
       01 WS-C PIC -(3)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(3 7 5) TO WS-A
           MOVE FUNCTION LENGTH("ABCD") TO WS-B
           MOVE FUNCTION INTEGER(-2.5) TO WS-C
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY WS-C
           STOP RUN.
