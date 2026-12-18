      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-10
      *> rules: [2002-GR-A.2.6.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR10 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What observable program result, such as a status key
      *> value or data received by a RECEIVE, does the 2002 text fix for
      *> SEND WITH ESI/EMI/EGI, given that the MCS and its destinations
      *> are implementor-defined? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDEMI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RUN      PIC X VALUE "N".
       01 WS-MSG      PIC X(10) VALUE "HELLO".
       01 WS-COUNT    PIC 9 VALUE 0.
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
           IF WS-RUN = "Y"
              MOVE 1 TO OUT-DEST-COUNT
              MOVE 5 TO OUT-TEXT-LEN
              MOVE "TERM1" TO OUT-SYM-DEST
              SEND OUT-CD FROM WS-MSG WITH ESI
              SEND OUT-CD FROM WS-MSG WITH EMI
              SEND OUT-CD FROM WS-MSG WITH EGI
              ADD 1 TO WS-COUNT
           END-IF
           DISPLAY "SENDS SKIPPED " WS-COUNT
           STOP RUN.
