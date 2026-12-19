      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_2-p2
      *> rules: [2002-GR-14.5.12.1.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.2 p2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: Checking is enabled by >>TURN; fatal GR1 sends
      *> EC-SIZE-ZERO-DIVIDE to the SIZE ERROR phrase, so it DISPLAYs
      *> SIZE ERROR and Q keeps 7. DISPLAY Q shows unedited numeric;
      *> what the text leaves to the implementor, which this test does
      *> not show: "It is implementor-defined which fatal exception
      *> conditions, if any, are detected at compile time" and, with
      *> checking off, "the implementor is not required to produce
      *> executable code": whether code exists is left open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 7.
       01 QE PIC Z.
       PROCEDURE DIVISION.
           DIVIDE D INTO 5 GIVING Q
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           MOVE Q TO QE
           DISPLAY QE
           STOP RUN.
