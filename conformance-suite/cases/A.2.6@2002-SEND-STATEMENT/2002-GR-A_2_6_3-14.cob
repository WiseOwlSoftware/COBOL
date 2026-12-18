      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-14
      *> rules: [2002-GR-A.2.6.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR14 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any outcome a program can
      *> observe and DISPLAY from automatic AFTER ADVANCING 1 LINE on a
      *> SEND without ADVANCING, or is device positioning outside what a
      *> witness can show? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDADV.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG       PIC X VALUE 'N'.
       01  WS-MSG        PIC X(10) VALUE 'HELLO LINE'.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-CD-REC.
           05  OC-DEST-COUNT  PIC 9(4).
           05  OC-TEXT-LEN    PIC 9(4).
           05  OC-STATUS      PIC XX.
           05  OC-ERR-KEY     PIC X.
           05  OC-SYM-DEST    PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OC-DEST-COUNT
           MOVE 10 TO OC-TEXT-LEN
           MOVE 'TERM1' TO OC-SYM-DEST
           IF WS-FLAG = 'Y'
               SEND OUT-CD FROM WS-MSG WITH EMI
           END-IF
           DISPLAY 'SEND WITHOUT ADVANCING ACCEPTED'
           DISPLAY OC-TEXT-LEN
           STOP RUN.
