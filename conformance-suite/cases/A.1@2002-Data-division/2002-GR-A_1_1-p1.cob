      *>--- conformance-case
      *> id: 2002-GR-A_1_1-p1
      *> rules: [2002-GR-A.1.1-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.1 p1 (Data division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> A.1.1: the communication section is in the data division; the
      *> CD is followed by none, one, or more record description
      *> entries. Annex A, the communication facility, is optional; what
      *> the text leaves to the implementor, which this test does not
      *> show: The communication facility of Annex A is an optional
      *> element that an implementation may omit, so a conforming
      *> compiler may refuse COMMUNICATION SECTION. Only acceptance of
      *> the form is portable. DISPLAY OUT-DEST-COUNT and OUT-ALL(1:8)
      *> also break portability; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT.
       01 OUT-REC.
          05 OUT-DEST-COUNT  PIC 9(4).
          05 OUT-TEXT-LEN    PIC 9(4).
          05 OUT-STATUS      PIC XX.
          05 OUT-ERR-KEY     PIC X.
          05 OUT-SYM-DEST    PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO OUT-SYM-DEST
           DISPLAY OUT-SYM-DEST(1:5)
           DISPLAY "CD OK"
           STOP RUN.
