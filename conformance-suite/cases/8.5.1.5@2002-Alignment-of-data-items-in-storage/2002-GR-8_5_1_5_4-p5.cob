      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-p5
      *> rules: [2002-GR-8.5.1.5.4-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.4 p5 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Each implementor who provides for special
      *> types of alignment shall specify the precise interpretations...
      *> shall describe the effect of the implicit FILLER; what the text
      *> leaves to the implementor, which this test does not show: 'Each
      *> implementor who provides for special types of alignment shall
      *> specify the precise interpretations' leaves open how
      *> SYNCHRONIZED places B, any implicit FILLER, and group size and
      *> content. Only that the form is accepted and the items keep
      *> their values is portable; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  A           PIC X.
           05  B           PIC S9(9) COMP SYNCHRONIZED.
           05  C           PIC X(3).
       01  B-OUT           PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Q" TO A
           MOVE 123456 TO B
           MOVE "XYZ" TO C
           MOVE B TO B-OUT
           DISPLAY A
           DISPLAY B-OUT
           DISPLAY C
           STOP RUN.
