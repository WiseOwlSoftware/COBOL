      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-4
      *> rules: [2002-GR-A.2.5.3-4]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR4 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: when data is available, NO DATA is ignored
      *> and control goes to imperative-statement-2, then to the end of
      *> RECEIVE; GR5a: no data runs imperative-statement-1; what the
      *> text leaves to the implementor, which this test does not show:
      *> GR5: 'The conditions under which data is not made available are
      *> defined by the implementor.' Which branch runs is open. The
      *> Annex A communication facility is optional. The test also
      *> DISPLAYs unedited numeric WS-CNT (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.1-113); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG            PIC X(80) VALUE SPACES.
       01 WS-FLAG           PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-IN-REC.
          05 CD-QUEUE       PIC X(12).
          05 CD-SUBQ1       PIC X(12).
          05 CD-SUBQ2       PIC X(12).
          05 CD-SUBQ3       PIC X(12).
          05 CD-MSG-DATE    PIC 9(6).
          05 CD-MSG-TIME    PIC 9(8).
          05 CD-SOURCE      PIC X(12).
          05 CD-TEXT-LEN    PIC 9(4).
          05 CD-END-KEY     PIC X.
          05 CD-STATUS-KEY  PIC XX.
          05 CD-MSG-COUNT   PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO CD-IN-REC
           MOVE "INQUEUE" TO CD-QUEUE
           RECEIVE CD-IN MESSAGE INTO WS-MSG
               NO DATA
                   MOVE "Y" TO WS-FLAG
               WITH DATA
                   MOVE "Y" TO WS-FLAG
           END-RECEIVE
           DISPLAY "FLAG " WS-FLAG
           DISPLAY "AFTER RECEIVE"
           STOP RUN.
