      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-11
      *> rules: [2002-GR-14.8.27.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR11 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR11: when a second PERFORM in the range of a
      *> first passes through the first's exit, the results are
      *> undefined; properly nested PERFORMs (GR3, GR6) are defined;
      *> what the text leaves to the implementor, which this test does
      *> not show: "The results of executing the following sequence of
      *> PERFORM statements are undefined and no exception condition is
      *> set" leaves open what an overlapping PERFORM does; only the
      *> avoided, properly nested form is portable (undefined: §2002:B.2
      *> item 37); by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFNEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01 WS-OUT PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM PARA-A
           MOVE WS-COUNT TO WS-OUT
           DISPLAY "MAIN " WS-OUT
           STOP RUN.
       PARA-A.
           DISPLAY "A-START"
           PERFORM PARA-B
           ADD 1 TO WS-COUNT
           DISPLAY "A-END".
       PARA-B.
           ADD 1 TO WS-COUNT
           DISPLAY "B".
