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
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does the 2002 text fix any observable
      *> effect of synchronization, such as GRP's length with slack
      *> bytes, or are the natural boundaries and slack wholly
      *> implementor-defined? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A PIC X.
          05 B PIC S9(4) BINARY SYNCHRONIZED.
          05 C PIC X(3).
       01 D PIC 9(4).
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
