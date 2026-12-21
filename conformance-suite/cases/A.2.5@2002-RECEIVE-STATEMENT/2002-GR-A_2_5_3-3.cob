      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-3
      *> rules: [2002-GR-A.2.5.3-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR3 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR3: transferred to ... identifier-1 aligned to
      *> the left without space fill. GR5: The conditions under which
      *> data is not made available are defined by the implementor; what
      *> the text leaves to the implementor, which this test does not
      *> show: RECEIVE is in Annex A, the optional communication
      *> facility, which an implementation may omit. GR5: 'conditions
      *> under which data is not made available are defined by the
      *> implementor'; whether any message arrives, and its length, is
      *> left open (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.1-113); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVFILL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AREA       PIC X(20) VALUE ALL "*".
       01 WS-FLAG       PIC X VALUE "N".
       01 WS-NODATA     PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           TEXT LENGTH IS CD-LEN
           END KEY IS CD-EKI
           STATUS KEY IS CD-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               MOVE "QUEUE1" TO CD-QUEUE
               RECEIVE CD-IN MESSAGE INTO WS-AREA
                   NO DATA MOVE "Y" TO WS-NODATA
               END-RECEIVE
           END-IF
           DISPLAY "RECEIVE ACCEPTED"
           STOP RUN.
