      *>--- conformance-case
      *> id: 2002-SR-A_2_2_2-1-legal
      *> rules: [2002-SR-A.2.2.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.2.2 SR1 (DISABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-FLAG PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD INCD FOR INPUT.
       01 IN-AREA.
          05 IN-QUEUE      PIC X(12).
          05 IN-SUBQ1      PIC X(12).
          05 IN-SUBQ2      PIC X(12).
          05 IN-SUBQ3      PIC X(12).
          05 IN-DATE       PIC 9(6).
          05 IN-TIME       PIC 9(8).
          05 IN-SOURCE     PIC X(12).
          05 IN-LENGTH     PIC 9(4).
          05 IN-END-KEY    PIC X.
          05 IN-STATUS     PIC XX.
          05 IN-COUNT      PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUEA" TO IN-QUEUE
           IF W-FLAG = 1
              DISABLE INPUT INCD
           END-IF
           DISPLAY "QUEUE " IN-QUEUE
           DISPLAY "DISABLE INPUT NOT EXECUTED"
           STOP RUN.
