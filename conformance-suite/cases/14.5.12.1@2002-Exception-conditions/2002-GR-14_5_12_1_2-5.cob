      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_2-5
      *> rules: [2002-GR-14.5.12.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.2 GR5 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR5: with checking not enabled, the implementor
      *> defines whether execution continues and how receiving operands
      *> are affected; this program raises no exception (subscript 2 is
      *> in range); what the text leaves to the implementor, which this
      *> test does not show: "the implementor defines whether or not
      *> execution will continue, how it will continue, and how any
      *> receiving operands are affected": what follows an unchecked
      *> fatal exception is left open. The original also DISPLAYs
      *> unedited numeric items; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCNOCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TAB.
           05  WS-ELT PIC 9(2) OCCURS 3 TIMES.
       01  WS-IDX PIC 9 VALUE 2.
       01  WS-SUM PIC 9(3) VALUE 0.
       01  WS-ED3 PIC ZZ9.
       01  WS-ED2 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 10 TO WS-ELT (1)
           MOVE 20 TO WS-ELT (2)
           MOVE 30 TO WS-ELT (3)
           ADD WS-ELT (WS-IDX) TO WS-SUM
           ADD WS-ELT (3) TO WS-SUM
           MOVE WS-SUM TO WS-ED3
           DISPLAY "SUM=" WS-ED3
           MOVE WS-ELT (WS-IDX) TO WS-ED2
           DISPLAY "ELT2=" WS-ED2
           STOP RUN.
