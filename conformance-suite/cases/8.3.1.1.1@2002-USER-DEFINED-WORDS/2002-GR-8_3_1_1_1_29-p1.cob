      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_29-p1
      *> rules: [2002-GR-8.3.1.1.1.29-p1, 2014-GR-8.3.1.1.1.29-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.29 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule: never DISPLAY an unedited numeric item. WS-N TYPE
      *> AMT-T is PIC 9(3), and WS-A holds SECOND-PART PIC 9(2); 2002
      *> leaves their DISPLAY form to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPENM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF PIC 9(3).
       01 NAME-T TYPEDEF.
          05 FIRST-PART PIC X(3).
          05 SECOND-PART PIC X(2).
       01 WS-N TYPE AMT-T.
       01 WS-A TYPE NAME-T.
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 1234 TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           MOVE "ABCDEFG" TO WS-A
           DISPLAY WS-A
           DISPLAY FIRST-PART OF WS-A
           DISPLAY SECOND-PART OF WS-A
           STOP RUN.
