      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-p3
      *> rules: [2002-GR-8.5.1.5.4-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.4 p3 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Data items that are aligned on these natural
      *> boundaries in such a way as to avoid such additional machine
      *> operations are defined to be synchronized; what the text leaves
      *> to the implementor, which this test does not show: 8.5.1.5.4
      *> p5: 'Each implementor who provides for special types of
      *> alignment shall specify the precise interpretations'. Where a
      *> SYNCHRONIZED item lies and what implicit FILLER is added are
      *> left open, so only acceptance and values show; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A PIC X.
          05 B PIC S9(4) COMPUTATIONAL SYNCHRONIZED.
          05 C PIC X(3).
       01 D PIC Z(3)9.
       PROCEDURE DIVISION.
           MOVE "X" TO A
           MOVE 1234 TO B
           MOVE "ABC" TO C
           ADD 1 TO B
           MOVE B TO D
           DISPLAY A
           DISPLAY D
           DISPLAY C
           STOP RUN.
