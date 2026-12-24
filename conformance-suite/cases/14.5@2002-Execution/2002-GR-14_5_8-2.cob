      *>--- conformance-case
      *> id: 2002-GR-14_5_8-2
      *> rules: [2002-GR-14.5.8-2]
      *> accept: [2002]
      *> requires: [2002-B.3-5]
      *> source-format: fixed
      *>---
      *> §2002:14.5.8 GR2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 14.5.8
      *> GR2: "If the receiving data item is described as a
      *> floating-point numeric item, the alignment of the data is
      *> specified by the implementor."; what the text leaves to the
      *> implementor, which this test does not show: "the alignment of
      *> the data is specified by the implementor" leaves the placement
      *> of data in a FLOAT-LONG item open. Only the value carried
      *> through to edited items shows; the original DISPLAYs unedited
      *> N-INT (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-5); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F-LONG    USAGE FLOAT-LONG.
       01  N-OUT     PIC 9.9.
       01  N-INT     PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2.5 TO F-LONG
           IF F-LONG = 2.5
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE F-LONG TO N-OUT
           DISPLAY N-OUT
           MOVE 12 TO F-LONG
           MOVE F-LONG TO N-INT
           DISPLAY N-INT
           STOP RUN.
