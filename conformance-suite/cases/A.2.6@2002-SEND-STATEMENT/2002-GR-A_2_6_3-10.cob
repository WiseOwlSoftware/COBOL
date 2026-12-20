      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-10
      *> rules: [2002-GR-A.2.6.3-10]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR10 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR10: 'The WITH EMI phrase indicates to the MCS
      *> that the message is complete'; the MCS's segment, message and
      *> group control is never visible to a DISPLAY; what the text
      *> leaves to the implementor, which this test does not show: The
      *> SEND statement belongs to the communication facility of Annex
      *> A, an optional element an implementation may omit. GR10's
      *> effect lies inside the MCS, which no portable program can
      *> observe. The test also DISPLAYs the unedited numeric WS-COUNT;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDEMI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RUN      PIC 9 VALUE 0.
       01 WS-MSG      PIC X(10) VALUE "HELLO".
       01 WS-COUNT    PIC 9 VALUE 0.
       01 WS-COUNT-E  PIC Z9.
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
           IF WS-RUN = 1
              MOVE 1 TO OUT-DEST-COUNT
              MOVE 5 TO OUT-TEXT-LEN
              MOVE "TERM1" TO OUT-SYM-DEST
              SEND OUT-CD FROM WS-MSG WITH ESI
              SEND OUT-CD FROM WS-MSG WITH EMI
              SEND OUT-CD FROM WS-MSG WITH EGI
              ADD 1 TO WS-COUNT
           END-IF
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "SENDS SKIPPED " WS-COUNT-E
           STOP RUN.
