      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-12
      *> rules: [2002-GR-A.1.2.3-12]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR12 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR12: data-name-9 'is set only by the MCS as
      *> part of the execution of a RECEIVE statement'; the test runs no
      *> RECEIVE and shows only END KEY size (GR2 i); what the text
      *> leaves to the implementor, which this test does not show: The
      *> communication facility of Annex A is optional. Whether a
      *> message group, message or segment ends depends on the MCS and
      *> on queues 'previously defined to the message control system'
      *> (GR4). The rule needs RECEIVE, which no portable program can
      *> run; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDKEY9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4) VALUE 0.
       01 WS-LEN-ED PIC Z(3)9.
       01 WS-FLAG PIC X VALUE "N".
       01 WS-MSG PIC X(80) VALUE SPACES.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           END KEY IS CD-END-KEY
           TEXT LENGTH IS CD-TEXT-LEN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               RECEIVE CDIN SEGMENT INTO WS-MSG
               IF CD-END-KEY = "1"
                   DISPLAY "END OF SEGMENT"
               END-IF
           END-IF
           MOVE FUNCTION LENGTH (CD-END-KEY) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-ED
           DISPLAY WS-LEN-ED
           DISPLAY "CD END KEY ACCEPTED"
           STOP RUN.
