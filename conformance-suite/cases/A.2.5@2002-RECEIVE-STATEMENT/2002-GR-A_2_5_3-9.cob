      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-9
      *> rules: [2002-GR-A.2.5.3-9]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR9 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR9b: segment shorter than identifier-1 is aligned
      *> left and positions not occupied by the segment are not changed;
      *> GR5: conditions for no data are implementor-defined; what the
      *> text leaves to the implementor, which this test does not show:
      *> RECEIVE belongs to the communication facility of Annex A, an
      *> optional element. Also GR5: 'The conditions under which data is
      *> not made available are defined by the implementor'. Whether an
      *> MCS, queue TESTQ or any message exists is open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.1-113); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVSEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AREA PIC X(10) VALUE ALL "*".
       01 WS-SW   PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD INCD FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-SW = "Y"
               MOVE "TESTQ" TO IN-QUEUE
               RECEIVE INCD SEGMENT INTO WS-AREA
                   NO DATA
                       CONTINUE
                   WITH DATA
                       CONTINUE
               END-RECEIVE
           END-IF
           DISPLAY "RECEIVE SEGMENT ACCEPTED"
           STOP RUN.
