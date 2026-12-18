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
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: For a group containing a SYNCHRONIZED
      *> item, what implicit FILLER does the implementor insert, and
      *> what do statements using the whole group (e.g. MOVE GRP,
      *> DISPLAY GRP) produce? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  A           PIC X.
           05  B           PIC S9(9) COMP SYNCHRONIZED.
           05  C           PIC X(3).
       01  B-OUT           PIC 9(6).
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
